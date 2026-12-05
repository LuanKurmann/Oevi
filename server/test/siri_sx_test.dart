import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oevi_server/oevi_server.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

String get _sample =>
    File('test/fixtures/siri_sx_sample.xml').readAsStringSync();

void main() {
  final now = DateTime.utc(2026, 12, 5, 10);

  test('parst Meldungen, höchste Version gewinnt', () {
    final list = parseSiriSx(_sample);
    expect(list.map((s) => s.id), [
      'ch:1:sstid:100001:a',
      'ch:1:sstid:100001:b',
      'ch:1:sstid:100001:alt',
    ]);
    final a = list.first;
    expect(a.version, 2);
    expect(a.severity, 'severe');
    expect(a.texts['de']!['summary'], 'Störung Bern–Zürich (verlängert)');
    expect(a.lines, {'IC1'});
    expect(a.validity.single.end, DateTime.utc(2026, 12, 5, 19));
    final b = list[1];
    expect(b.planned, isTrue);
    expect(b.stops, {'ch:1:sloid:90014:0:4'});
    expect(b.texts['de']!['recommendation'], 'Ersatzbus');
    expect(b.isRelevantAt(now), isTrue);
    expect(list[2].isRelevantAt(now), isFalse);
    expect(list[2].validity, hasLength(1));
    expect(() => parseSiriSx('<kaputt'), throwsFormatException);
  });

  test('Texte aus PublishingActions, Sprache gross geschrieben', () {
    final first = parseSiriSx(
      _sample.replaceFirst(
        RegExp(
          r'<PtSituationElement>\s*<SituationNumber>ch:1:sstid:100001:a'
          r'</SituationNumber>\s*<Version>2.*?</PtSituationElement>',
          dotAll: true,
        ),
        '',
      ),
    ).first;
    expect(first.texts['de']!['summary'], 'Störung Bern–Zürich');
    expect(first.texts['fr']!['summary'], 'Perturbation Berne–Zurich');
    expect(first.texts['de']!['description'], 'Weichenstörung.');
    expect(first.stops, containsAll(['ch:1:sloid:7000', 'Bern']));
    expect(first.lines, containsAll(['ch:1:slnid:1', 'IC1']));
    final json = first.toJson('fr');
    expect(json['summary'], 'Perturbation Berne–Zurich');
    expect(first.toJson('it')['summary'], 'Störung Bern–Zürich');
  });

  group('Feed', () {
    late List<http.Request> calls;
    late http.Response Function(http.Request) answer;

    SiriSxFeed feed({bool off = false}) => SiriSxFeed(
      feeds: off
          ? const []
          : [
              (url: Uri.parse('https://sx.test/a'), key: 'k'),
              (url: Uri.parse('https://sx.test/b'), key: 'k2'),
            ],
      client: MockClient((r) async {
        calls.add(r);
        return answer(r);
      }),
      metrics: Metrics(now),
      interval: const Duration(milliseconds: 10),
      clock: () => now,
    );

    setUp(() {
      calls = [];
      answer = (r) => r.url.path == '/a'
          ? http.Response.bytes(utf8.encode(_sample), 200)
          : http.Response('nein', 403);
    });

    test('ohne Schlüssel: nichts', () async {
      final f = feed(off: true)..start();
      await f.refresh();
      expect(calls, isEmpty);
      expect(f.query(lines: {}, stops: {}, lang: 'de')['available'], isFalse);
      f.stop();
    });

    test('holt, filtert, behält bei Ausfall den alten Stand', () async {
      final f = feed();
      await f.refresh();
      expect(calls, hasLength(2));
      expect(calls.first.headers['Authorization'], 'Bearer k');
      expect(calls.last.headers['Authorization'], 'Bearer k2');
      expect(f.situations, hasLength(2));
      expect(f.updatedAt, now);

      final byLine = f.query(lines: {'IC1'}, stops: {}, lang: 'de');
      expect(byLine['available'], isTrue);
      expect(
        (byLine['situations']! as List).single,
        containsPair('id', 'ch:1:sstid:100001:a'),
      );
      final byStop = f.query(
        lines: {},
        stops: {'ch:1:sloid:90014:0:4'},
        lang: 'de',
      );
      expect(
        (byStop['situations']! as List).single,
        containsPair('planned', true),
      );
      expect(
        (f.query(lines: {}, stops: {}, lang: 'de', limit: 1)['situations']!
                as List)
            .length,
        1,
      );

      expect(f.lastStatus, {'/a': 200, '/b': 403});
      answer = (_) => throw const SocketException('weg');
      await f.refresh();
      expect(f.situations, hasLength(2));
      expect(f.lastStatus['/a'], 0);
      answer = (_) => http.Response('<kaputt', 200);
      await f.refresh();
      expect(f.lastStatus['/a'], -1);
      expect(f.situations, hasLength(2));
    });

    test('regelmässig', () async {
      final f = feed()
        ..start()
        ..start();
      await Future<void>.delayed(const Duration(milliseconds: 35));
      f.stop();
      expect(calls.length, greaterThanOrEqualTo(4));
    });
  });

  group('Endpunkt', () {
    OeviServer make({String key = ''}) => OeviServer(
      config: ServerConfig(
        ojpApiKey: 'x',
        siriSxFeeds: [
          if (key.isNotEmpty) (url: Uri.parse('https://sx.test/a'), key: key),
        ],
        clientPerMinute: 2,
      ),
      client: MockClient(
        (r) async => http.Response.bytes(utf8.encode(_sample), 200),
      ),
      clock: () => now,
    );

    Future<Response> get(OeviServer s, String q) async => await s.handler(
      Request('GET', Uri.parse('http://localhost/disruptions$q')),
    );

    test('aus, an, Filter, Grenzen', () async {
      final off = await get(make(), '');
      expect(off.statusCode, 200);
      expect(
        jsonDecode(await off.readAsString()),
        containsPair('available', false),
      );

      final s = make(key: 'k');
      await s.siriSx.refresh();
      final r = await get(s, '?line=IC1&lang=fr');
      final body = jsonDecode(await r.readAsString()) as Map<String, Object?>;
      expect(body['available'], isTrue);
      expect(body['situations']! as List, hasLength(1));
      final many = List.generate(51, (i) => 'line=$i').join('&');
      expect((await get(s, '?$many')).statusCode, 400);
      expect((await get(s, '')).statusCode, 429);
      expect(
        (await s.handler(
          Request('POST', Uri.parse('http://localhost/disruptions')),
        )).statusCode,
        405,
      );
    });

    test('Konfiguration aus der Umgebung', () {
      final c = ServerConfig.fromEnvironment({
        'OJP_API_KEY': 'x',
        'SIRI_SX_UNPLANNED_API_KEY': 'u',
        'SIRI_SX_PLANNED_API_KEY': 'p',
        'SIRI_SX_PLANNED_URL': 'https://b.test/y',
        'SIRI_SX_INTERVAL_SECONDS': '300',
      });
      expect(c.siriSxFeeds.map((f) => (f.url.toString(), f.key)), [
        (ServerConfig.unplannedUrl, 'u'),
        ('https://b.test/y', 'p'),
      ]);
      expect(c.siriSxInterval, const Duration(minutes: 5));
      final only = ServerConfig.fromEnvironment({
        'OJP_API_KEY': 'x',
        'SIRI_SX_UNPLANNED_API_KEY': 'u',
      });
      expect(only.siriSxFeeds.single.url.path, '/la/siri-sx-unplanned');
      // Ohne Token kein Feed, auch nicht mit dem OJP-Schlüssel.
      expect(
        ServerConfig.fromEnvironment({'OJP_API_KEY': 'x'}).siriSxFeeds,
        isEmpty,
      );
    });
  });
}
