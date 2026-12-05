import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oevi_server/oevi_server.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

String ser(String stop, {String time = '2026-12-05T10:00:00Z'}) =>
    '''
<?xml version="1.0" encoding="UTF-8"?>
<OJP xmlns="http://www.vdv.de/ojp" xmlns:siri="http://www.siri.org.uk/siri" version="2.0">
  <OJPRequest><siri:ServiceRequest>
    <siri:RequestTimestamp>$time</siri:RequestTimestamp>
    <siri:RequestorRef>Oevi</siri:RequestorRef>
    <OJPStopEventRequest>
      <siri:RequestTimestamp>$time</siri:RequestTimestamp>
      <siri:MessageIdentifier>${time.hashCode}</siri:MessageIdentifier>
      <Location><PlaceRef><StopPlaceRef>$stop</StopPlaceRef></PlaceRef><DepArrTime>$time</DepArrTime></Location>
    </OJPStopEventRequest>
  </siri:ServiceRequest></OJPRequest>
</OJP>''';

const lir = '''
<OJP xmlns="http://www.vdv.de/ojp"><OJPRequest><ServiceRequest>
<OJPLocationInformationRequest><InitialInput><Name>Bern</Name></InitialInput></OJPLocationInformationRequest>
</ServiceRequest></OJPRequest></OJP>''';

void main() {
  group('Konfiguration', () {
    test('Standardwerte und Umgebung', () {
      final c = ServerConfig.fromEnvironment({'OJP_API_KEY': ' geheim '});
      expect(c.ojpApiKey, 'geheim');
      expect(c.port, 8080);
      expect(c.upstreamPerMinute, 45);
      expect(c.statsToken, isEmpty);
      expect(c.alertWebhook, isNull);
      expect(c.trustProxy, isTrue);
      final d = ServerConfig.fromEnvironment({
        'OJP_API_KEY': 'k',
        'PORT': '9000',
        'CACHE_DEPARTURES_SECONDS': '30',
        'UPSTREAM_PER_DAY': '100',
        'STATS_TOKEN': 't',
        'ALERT_WEBHOOK_URL': 'https://hooks.example/x',
        'TRUST_PROXY': 'false',
        'OJP_ENDPOINT': 'https://ojp.example',
      });
      expect(d.port, 9000);
      expect(d.departuresTtl, const Duration(seconds: 30));
      expect(d.upstreamPerDay, 100);
      expect(d.statsToken, 't');
      expect(d.alertWebhook, Uri.parse('https://hooks.example/x'));
      expect(d.trustProxy, isFalse);
      expect(d.ojpEndpoint, 'https://ojp.example');
    });

    test('ohne Schlüssel oder mit Unsinn: Fehler', () {
      expect(() => ServerConfig.fromEnvironment({}), throwsFormatException);
      expect(
        () => ServerConfig.fromEnvironment({'OJP_API_KEY': 'k', 'PORT': 'x'}),
        throwsFormatException,
      );
      expect(
        () => ServerConfig.fromEnvironment({'OJP_API_KEY': 'k', 'PORT': '-1'}),
        throwsFormatException,
      );
    });
  });

  group('Anfragen erkennen', () {
    test('Abfahrten und Suche, Zeitstempel zählen nicht', () {
      final a = classifyOjp(ser('8507000'))!;
      final b = classifyOjp(ser('8507000', time: '2026-12-05T10:00:17Z'))!;
      expect(a.type, OjpRequestType.departures);
      expect(a.key, b.key);
      expect(a.key, isNot(classifyOjp(ser('8507100'))!.key));
      expect(a.key, isNot(contains('2026-12-05')));
      expect(classifyOjp(lir)!.type, OjpRequestType.locations);
    });

    test('Verbindungen: Zeit zählt auf die Minute genau', () {
      String trip(String time) =>
          '<OJP><OJPTripRequest><RequestTimestamp>x</RequestTimestamp>'
          '<Origin><DepArrTime>$time</DepArrTime></Origin></OJPTripRequest></OJP>';
      final a = classifyOjp(trip('2026-12-05T10:00:17Z'))!;
      expect(a.type, OjpRequestType.trips);
      expect(a.key, classifyOjp(trip('2026-12-05T10:00:48Z'))!.key);
      expect(a.key, isNot(classifyOjp(trip('2026-12-05T10:01:00Z'))!.key));
      expect(a.key, contains('2026-12-05T10:00:00.000Z'));
      expect(classifyOjp(trip('Unsinn'))!.key, isNot(contains('Unsinn')));
    });

    test('anderes, mehrere oder kaputt: abgelehnt', () {
      expect(classifyOjp('<OJP><OJPTripInfoRequest/></OJP>'), isNull);
      expect(
        classifyOjp('<OJP><OJPTripRequest/><OJPStopEventRequest/></OJP>'),
        isNull,
      );
      expect(
        classifyOjp(
          '<OJP><OJPStopEventRequest/><OJPLocationInformationRequest/></OJP>',
        ),
        isNull,
      );
      expect(classifyOjp('<kaputt'), isNull);
    });

    test('Wetter: runden, prüfen, Schlüssel', () {
      final w = normalizeWeather({
        'latitude': '46.94809',
        'longitude': '7.44744',
        'current': 'weather_code,temperature_2m',
        'extra': 'weg',
      })!;
      expect(w.query, {
        'latitude': '46.95',
        'longitude': '7.45',
        'current': 'weather_code,temperature_2m',
      });
      expect(w.key, 'weather|46.95|7.45|weather_code,temperature_2m');
      expect(normalizeWeather({'latitude': '46.9'}), isNull);
      expect(normalizeWeather({'latitude': '95', 'longitude': '7'}), isNull);
      expect(
        normalizeWeather({'latitude': '1', 'longitude': '2', 'current': 'a;b'}),
        isNull,
      );
      expect(
        normalizeWeather({'latitude': '1', 'longitude': '2'})!.query['current'],
        'weather_code,temperature_2m',
      );
    });
  });

  group('Limits', () {
    final t0 = DateTime.utc(2026, 12, 5, 10);

    test('gleitendes Fenster', () {
      final w = SlidingWindow(2, const Duration(minutes: 1));
      expect(w.tryAcquire(t0), isTrue);
      expect(w.retryAfter(t0), Duration.zero);
      expect(w.tryAcquire(t0.add(const Duration(seconds: 10))), isTrue);
      expect(w.tryAcquire(t0.add(const Duration(seconds: 20))), isFalse);
      expect(
        w.retryAfter(t0.add(const Duration(seconds: 20))),
        const Duration(seconds: 40),
      );
      expect(w.used(t0.add(const Duration(seconds: 61))), 1);
      expect(w.tryAcquire(t0.add(const Duration(seconds: 61))), isTrue);
    });

    test('Tageskontingent beginnt um Mitternacht UTC neu', () {
      final d = DailyBudget(2);
      expect(d.tryAcquire(t0), isTrue);
      expect(d.tryAcquire(t0), isTrue);
      expect(d.tryAcquire(t0), isFalse);
      expect(d.used(t0), 2);
      expect(d.retryAfter(t0), const Duration(hours: 14));
      expect(d.tryAcquire(t0.add(const Duration(hours: 14))), isTrue);
    });

    test('je Client, Vergessenes wird aufgeräumt', () {
      final c = ClientLimiter(1);
      expect(c.tryAcquire('a', t0), isTrue);
      expect(c.tryAcquire('a', t0), isFalse);
      expect(c.tryAcquire('b', t0), isTrue);
      expect(c.size, 2);
      expect(c.tryAcquire('c', t0.add(const Duration(minutes: 2))), isTrue);
      expect(c.size, 1);
    });
  });

  group('Zwischenspeicher', () {
    final t0 = DateTime.utc(2026);
    CachedResponse r(int i) =>
        CachedResponse(status: 200, body: [i], contentType: 'x', storedAt: t0);

    test('frisch, veraltet, Grösse begrenzt', () {
      final c = ResponseCache(maxEntries: 2)
        ..put('a', r(1))
        ..put('b', r(2))
        ..put('a', r(3))
        ..put('c', r(4));
      expect(c.length, 2);
      expect(c.fresh('b', const Duration(seconds: 5), t0), isNull);
      expect(c.fresh('a', const Duration(seconds: 5), t0)!.body, [3]);
      final later = t0.add(const Duration(seconds: 10));
      expect(c.fresh('a', const Duration(seconds: 5), later), isNull);
      expect(
        c.stale(
          'a',
          const Duration(seconds: 5),
          const Duration(minutes: 1),
          later,
        ),
        isNotNull,
      );
      expect(
        c.stale('a', const Duration(seconds: 5), Duration.zero, later),
        isNull,
      );
      expect(
        c.stale('x', const Duration(seconds: 5), Duration.zero, later),
        isNull,
      );
    });

    test('laufende Anfrage wird geteilt und danach vergessen', () async {
      final c = ResponseCache(maxEntries: 10);
      final done = Completer<CachedResponse>();
      final f = c.run('k', () => done.future);
      expect(c.inFlight('k'), same(f));
      done.complete(r(1));
      await f;
      await Future<void>.delayed(Duration.zero);
      expect(c.inFlight('k'), isNull);
      final failing = c.run('e', () => Future.error(StateError('x')));
      await expectLater(failing, throwsStateError);
      await Future<void>.delayed(Duration.zero);
      expect(c.inFlight('e'), isNull);
    });
  });

  group('Server', () {
    late DateTime now;
    late List<http.Request> upstream;
    late List<String> webhooks;
    late FutureOr<http.Response> Function(http.Request) ojp;
    late FutureOr<http.Response> Function(http.Request) weather;

    OeviServer make({
      int perMinute = 45,
      int perDay = 19000,
      int perClient = 60,
      String stats = 'geheim',
      bool trustProxy = true,
      int maxBody = 16 * 1024,
      int alertPercent = 80,
    }) => OeviServer(
      config: ServerConfig(
        ojpApiKey: 'schluessel',
        ojpEndpoint: 'https://ojp.test/ojp20',
        weatherEndpoint: 'https://wetter.test/v1/forecast',
        upstreamPerMinute: perMinute,
        upstreamPerDay: perDay,
        clientPerMinute: perClient,
        statsToken: stats,
        alertWebhook: Uri.parse('https://hooks.test/x'),
        trustProxy: trustProxy,
        maxBodyBytes: maxBody,
        alertDailyPercent: alertPercent,
      ),
      client: MockClient((request) async {
        if (request.url.host == 'hooks.test') {
          webhooks.add(
            (jsonDecode(request.body) as Map<String, Object?>)['text']!
                as String,
          );
          return http.Response('', 204);
        }
        upstream.add(request);
        return request.url.host == 'ojp.test'
            ? await ojp(request)
            : await weather(request);
      }),
      clock: () => now,
    );

    setUp(() {
      now = DateTime.utc(2026, 12, 5, 10);
      upstream = [];
      webhooks = [];
      ojp = (_) => http.Response(
        '<OJP>ok</OJP>',
        200,
        headers: {
          'content-type': 'application/xml',
          'x-ratelimit-remaining-minute': '44',
          'x-quota-remaining': '19999',
          'x-other': '1',
        },
      );
      weather = (_) => http.Response('{"current":{}}', 200);
    });

    Future<Response> post(
      OeviServer s,
      String body, {
      String client = '1.2.3.4',
    }) async => await s.handler(
      Request(
        'POST',
        Uri.parse('http://localhost/ojp'),
        body: body,
        headers: {'x-forwarded-for': '$client, 10.0.0.1'},
      ),
    );

    Future<Response> get(
      OeviServer s,
      String path, {
      Map<String, String> headers = const {},
      String method = 'GET',
    }) async => await s.handler(
      Request(method, Uri.parse('http://localhost/$path'), headers: headers),
    );

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('Gesundheit, unbekannte Pfade, falsche Methode', () async {
      final s = make();
      expect((await get(s, 'healthz')).statusCode, 200);
      expect((await get(s, '')).statusCode, 200);
      expect((await get(s, 'healthz', method: 'HEAD')).statusCode, 200);
      expect((await get(s, 'admin')).statusCode, 404);
      expect((await get(s, 'ojp')).statusCode, 405);
    });

    test('Datenschutz und Impressum in vier Sprachen', () async {
      final s = make();
      final de = await get(s, 'datenschutz');
      expect(de.statusCode, 200);
      expect(de.headers['content-type'], startsWith('text/html'));
      expect(de.headers['content-language'], 'de');
      final body = await de.readAsString();
      expect(body, contains('Datenschutzerklärung'));
      expect(body, contains('luan@kurmann.dev'));
      expect(body, contains('Infomaniak'));
      expect(body, contains('href="/impressum?lang=de"'));

      final fr = await get(
        s,
        'impressum',
        headers: {'accept-language': 'fr-CH,fr;q=0.9,en;q=0.5'},
      );
      expect(fr.headers['content-language'], 'fr');
      expect(await fr.readAsString(), contains('Mentions légales'));

      for (final (lang, title) in [
        ('it', 'Protezione dei dati'),
        ('en', 'Privacy policy'),
        ('fr', 'Protection des données'),
      ]) {
        final r = await get(s, 'datenschutz?lang=$lang');
        expect(await r.readAsString(), contains(title));
      }
      for (final (lang, title) in [
        ('it', 'Note legali'),
        ('en', 'Legal notice'),
        ('de', 'Impressum'),
      ]) {
        final r = await get(s, 'impressum?lang=$lang');
        expect(await r.readAsString(), contains(title));
      }
      // Unbekannte Sprache: Deutsch.
      final xx = await get(
        s,
        'impressum?lang=xx',
        headers: {'accept-language': 'ja'},
      );
      expect(xx.headers['content-language'], 'de');
      expect((await get(s, 'impressum', method: 'HEAD')).statusCode, 200);
    });

    test('Sprachwahl', () {
      expect(pickLanguage('it', 'fr'), 'it');
      expect(pickLanguage(null, 'en-GB;q=0.8, de;q=0.5'), 'en');
      expect(pickLanguage(null, null), 'de');
    });

    test(
      'Fahrplan: weiterleiten mit Schlüssel, dann aus dem Speicher',
      () async {
        final s = make();
        final first = await post(s, ser('8507000'));
        expect(first.statusCode, 200);
        expect(first.headers['x-oevi-cache'], 'miss');
        expect(await first.readAsString(), '<OJP>ok</OJP>');
        expect(upstream.single.headers['Authorization'], 'Bearer schluessel');
        expect(upstream.single.url.toString(), 'https://ojp.test/ojp20');

        now = now.add(const Duration(seconds: 10));
        final second = await post(
          s,
          ser('8507000', time: '2026-12-05T10:00:10Z'),
          client: '5.6.7.8',
        );
        expect(second.headers['x-oevi-cache'], 'hit');
        expect(upstream, hasLength(1));

        // Nach 20 s frisch holen.
        now = now.add(const Duration(seconds: 11));
        expect((await post(s, ser('8507000'))).headers['x-oevi-cache'], 'miss');
        expect(upstream, hasLength(2));
        expect(s.metrics.quota, {
          'x-ratelimit-remaining-minute': 44,
          'x-quota-remaining': 19999,
        });
        expect(s.metrics.requestCount('ojp', 'hit'), 1);
        expect(s.metrics.upstreamCount('ojp'), 2);
      },
    );

    test('gleichzeitige gleiche Anfragen: nur eine geht hinaus', () async {
      final gate = Completer<void>();
      ojp = (_) async {
        await gate.future;
        return http.Response('<OJP/>', 200);
      };
      final s = make();
      final a = post(s, ser('1'));
      await settle();
      final b = post(s, ser('1'), client: '9.9.9.9');
      await settle();
      gate.complete();
      final results = await Future.wait([a, b]);
      expect(results.map((r) => r.headers['x-oevi-cache']), [
        'miss',
        'coalesced',
      ]);
      expect(upstream, hasLength(1));
    });

    test(
      'gleichzeitig und Quelle gestört: beide bekommen einen Fehler',
      () async {
        final gate = Completer<void>();
        ojp = (_) async {
          await gate.future;
          return http.Response('', 500);
        };
        final s = make();
        final a = post(s, ser('1'));
        await settle();
        final b = post(s, ser('1'));
        await settle();
        gate.complete();
        final results = await Future.wait([a, b]);
        expect(results.map((r) => r.statusCode), [502, 502]);
      },
    );

    test('nur erlaubte und kleine Anfragen', () async {
      final s = make(maxBody: 400);
      expect(
        (await post(s, '<OJP><OJPExchangePointsRequest/></OJP>')).statusCode,
        400,
      );
      expect(
        (await post(s, '<OJP><OJPTripRequest/></OJP>')).statusCode,
        isNot(400),
      );
      upstream.clear();
      expect((await post(s, 'x' * 500)).statusCode, 413);
      final streamed = await s.handler(
        Request(
          'POST',
          Uri.parse('http://localhost/ojp'),
          body: Stream.value(utf8.encode('y' * 500)),
        ),
      );
      expect(streamed.statusCode, 413);
      expect(upstream, isEmpty);
    });

    test('Grenze je Gerät', () async {
      final s = make(perClient: 2);
      await post(s, ser('1'));
      await post(s, ser('1'));
      final third = await post(s, ser('1'));
      expect(third.statusCode, 429);
      expect(third.headers['retry-after'], '60');
      expect((await post(s, ser('1'), client: '8.8.8.8')).statusCode, 200);
    });

    test('ohne Proxy-Vertrauen zählt die Verbindung', () async {
      final s = make(perClient: 1, trustProxy: false);
      await post(s, ser('1'));
      // Ohne Verbindungsinfo: gemeinsamer Eimer „unbekannt“.
      expect((await post(s, ser('1'), client: '8.8.8.8')).statusCode, 429);
    });

    test('Minutenlimit: Notreserve, sonst 503, und eine Warnung', () async {
      final s = make(perMinute: 1);
      await post(s, ser('A'));
      now = now.add(const Duration(seconds: 25)); // A ist veraltet
      final stale = await post(s, ser('A'));
      expect(stale.headers['x-oevi-cache'], 'stale');
      final none = await post(s, ser('B'));
      expect(none.statusCode, 503);
      expect(int.parse(none.headers['retry-after']!), greaterThan(0));
      await settle();
      expect(webhooks.single, contains('Minutenlimit'));
      expect(s.metrics.requestCount('ojp', 'budget_minute'), 2);
    });

    test('Tageskontingent: Warnung ab 80 % und wenn aufgebraucht', () async {
      final s = make(perDay: 5);
      for (var i = 0; i < 5; i++) {
        now = now.add(const Duration(seconds: 30));
        await post(s, ser('S$i'));
      }
      final over = await post(s, ser('X'));
      expect(over.statusCode, 503);
      await settle();
      expect(webhooks, hasLength(2));
      expect(webhooks.first, contains('4 von 5'));
      expect(webhooks.last, contains('aufgebraucht'));
    });

    test('Warnung nach dem gemeldeten Kontingent des Schlüssels', () async {
      ojp = (_) => http.Response(
        '<OJP/>',
        200,
        headers: {'x-quota-remaining': '3000', 'x-quota-limit': '20000'},
      );
      final s = make();
      await post(s, ser('1'));
      await post(s, ser('2'));
      await settle();
      expect(webhooks.single, contains('85 %'));
      expect(webhooks.single, contains('noch 3000 von 20000'));
    });

    test('Störungen der Quelle', () async {
      final s = make();
      // Zuerst ein guter Stand für die Notreserve.
      await post(s, ser('A'));
      now = now.add(const Duration(seconds: 30));

      ojp = (_) => http.Response('', 500);
      expect((await post(s, ser('A'))).headers['x-oevi-cache'], 'stale');
      expect((await post(s, ser('B'))).statusCode, 502);

      ojp = (_) => http.Response('', 429);
      expect((await post(s, ser('C'))).statusCode, 503);

      ojp = (_) => throw http.ClientException('weg');
      expect((await post(s, ser('D'))).statusCode, 504);
      ojp = (_) => throw TimeoutException('langsam');
      expect((await post(s, ser('E'))).statusCode, 504);
      await post(s, ser('F'));
      await settle();
      expect(webhooks, contains(contains('429')));
      // Fünf Fehler in Folge → Warnung.
      expect(webhooks, contains(contains('nicht erreichbar')));
      expect(s.metrics.lastUpstreamError, now);

      ojp = (_) => http.Response('nein', 401);
      final denied = await post(s, ser('G'));
      expect(denied.statusCode, 401);
      await settle();
      expect(webhooks.last, contains('OJP_API_KEY'));
      // Fehlerantworten werden nicht gespeichert.
      expect((await post(s, ser('G'))).headers['x-oevi-cache'], 'miss');
    });

    test('Wetter: runden, speichern, Fehler', () async {
      final s = make();
      final a = await get(s, 'weather?latitude=46.94809&longitude=7.44744');
      expect(a.statusCode, 200);
      expect(upstream.single.url.queryParameters['latitude'], '46.95');
      expect(upstream.single.url.host, 'wetter.test');
      final b = await get(s, 'weather?latitude=46.951&longitude=7.449');
      expect(b.headers['x-oevi-cache'], 'hit');
      expect((await get(s, 'weather?latitude=x')).statusCode, 400);

      weather = (_) => http.Response('', 500);
      expect((await get(s, 'weather?latitude=1&longitude=1')).statusCode, 502);
      weather = (_) => http.Response('', 429);
      expect((await get(s, 'weather?latitude=2&longitude=2')).statusCode, 503);
      weather = (_) => throw http.ClientException('weg');
      expect((await get(s, 'weather?latitude=3&longitude=3')).statusCode, 504);
      // Abgelaufen, Quelle gestört → Notreserve.
      now = now.add(const Duration(minutes: 16));
      expect(
        (await get(
          s,
          'weather?latitude=46.95&longitude=7.45',
        )).headers['x-oevi-cache'],
        'stale',
      );
    });

    test('Wetter: geteilt, Grenze je Gerät und Minute', () async {
      final gate = Completer<void>();
      weather = (_) async {
        await gate.future;
        return http.Response('{}', 200);
      };
      final s = make(perClient: 200);
      final a = get(s, 'weather?latitude=1&longitude=1');
      await settle();
      final b = get(s, 'weather?latitude=1&longitude=1');
      await settle();
      gate.complete();
      expect(
        (await Future.wait([a, b])).map((r) => r.headers['x-oevi-cache']),
        ['miss', 'coalesced'],
      );
      weather = (_) => http.Response('{}', 200);
      for (var i = 0; i < 119; i++) {
        await get(s, 'weather?latitude=${i / 10}&longitude=5');
      }
      expect((await get(s, 'weather?latitude=50&longitude=5')).statusCode, 503);

      final small = make(perClient: 1);
      await get(small, 'weather?latitude=1&longitude=1');
      expect(
        (await get(small, 'weather?latitude=1&longitude=1')).statusCode,
        429,
      );
    });

    test('Wetter gleichzeitig und gestört', () async {
      final gate = Completer<void>();
      weather = (_) async {
        await gate.future;
        return http.Response('', 500);
      };
      final s = make();
      final a = get(s, 'weather?latitude=1&longitude=1');
      await settle();
      final b = get(s, 'weather?latitude=1&longitude=1');
      await settle();
      gate.complete();
      expect((await Future.wait([a, b])).map((r) => r.statusCode), [502, 502]);
    });

    test('Statistik und Metriken nur mit Token', () async {
      final s = make();
      await post(s, ser('1'));
      await get(s, 'weather?latitude=1&longitude=1');
      expect((await get(s, 'stats')).statusCode, 401);
      expect(
        (await get(
          s,
          'stats',
          headers: {'authorization': 'Bearer falsch!'},
        )).statusCode,
        401,
      );
      final stats = await get(
        s,
        'stats',
        headers: {'authorization': 'Bearer geheim'},
      );
      expect(stats.statusCode, 200);
      final json =
          jsonDecode(await stats.readAsString()) as Map<String, Object?>;
      expect((json['requests']! as Map)['ojp.miss'], 1);
      expect((json['limits']! as Map)['oevi_upstream_day_used'], 1);
      expect(json['alertWebhook'], isTrue);
      expect(jsonEncode(json), isNot(contains('1.2.3.4')));

      final metrics = await get(s, 'metrics?token=geheim');
      final text = await metrics.readAsString();
      expect(
        text,
        contains('oevi_requests_total{route="ojp",outcome="miss"} 1'),
      );
      expect(
        text,
        contains('oevi_upstream_requests_total{api="weather",status="200"} 1'),
      );
      expect(
        text,
        contains('oevi_upstream_quota{header="x-quota-remaining"} 19999'),
      );
      expect(text, contains('oevi_upstream_day_limit 19000'));

      final off = make(stats: '');
      expect((await get(off, 'stats')).statusCode, 404);
      expect((await get(off, 'metrics')).statusCode, 404);
    });

    test('unerwartete Fehler → 500 ohne Details', () async {
      final s = make();
      final response = await s.handler(
        Request(
          'POST',
          Uri.parse('http://localhost/ojp'),
          body: Stream<List<int>>.error(StateError('kaputt')),
        ),
      );
      expect(response.statusCode, 500);
    });
  });

  group('Warnungen', () {
    test('einmal je Zeitraum, Fehler des Webhooks stören nicht', () async {
      var now = DateTime.utc(2026);
      var calls = 0;
      final alerts = Alerts(
        webhook: Uri.parse('https://hooks.test'),
        client: MockClient((_) async {
          calls++;
          throw http.ClientException('weg');
        }),
        clock: () => now,
      );
      expect(await alerts.notify('a', 'eins'), isTrue);
      expect(await alerts.notify('a', 'nochmals'), isFalse);
      now = now.add(const Duration(hours: 2));
      expect(await alerts.notify('a', 'zwei'), isTrue);
      expect(calls, 2);
      for (var i = 0; i < 25; i++) {
        await alerts.notify('k$i', 'm$i');
      }
      expect(alerts.recent, hasLength(20));

      final silent = Alerts(
        webhook: null,
        client: MockClient((_) async => http.Response('', 200)),
        clock: () => now,
      );
      expect(await silent.notify('x', 'ohne Webhook'), isTrue);
      expect(silent.recent.single, contains('ohne Webhook'));
    });
  });
}
