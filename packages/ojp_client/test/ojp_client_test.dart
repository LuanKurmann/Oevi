import 'package:ojp_client/ojp_client.dart';
import 'package:ojp_client/src/xml/xml_helpers.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

import 'helpers/fixtures.dart';

/// Transport-Attrappe: merkt sich Anfragen und liefert eine feste Antwort.
class FakeTransport implements OjpTransport {
  new(this.response);

  String response;
  OjpException? error;
  final List<String> requests = [];

  @override
  Future<String> send(String requestXml) async {
    requests.add(requestXml);
    if (error != null) throw error!;
    return response;
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 3, 6, 10);
  late FakeTransport transport;
  late OjpClient client;

  setUp(() {
    transport = FakeTransport(fixture('lir_bern.xml'));
    client = OjpClient(
      transport: transport,
      requestBuilder: OjpRequestBuilder(clock: () => now),
    );
  });

  test('searchStops liefert geparste Haltestellen', () async {
    final stops = await client.searchStops('Bern', maxResults: 5);
    expect(stops.first.name, 'Bern');
    expect(transport.requests.single, contains('<Name>Bern</Name>'));
    expect(
      transport.requests.single,
      contains('<NumberOfResults>5</NumberOfResults>'),
    );
  });

  test('searchStops mit leerer Eingabe sendet nichts', () async {
    expect(await client.searchStops('  '), isEmpty);
    expect(transport.requests, isEmpty);
  });

  test('stopsNear rundet Koordinaten vor dem Senden', () async {
    await client.stopsNear(
      GeoPosition(latitude: 46.948834, longitude: 7.439136),
      radiusMeters: 250,
    );
    final center = XmlDocument.parse(transport.requests.single).rootElement
        .descendantsNamed('Center')
        .single;
    expect(center.childText('Latitude'), '46.949000');
    expect(center.childText('Longitude'), '7.439000');
    expect(transport.requests.single, isNot(contains('46.948834')));
  });

  test('Rundung ist konfigurierbar', () async {
    final coarse = OjpClient(
      transport: transport,
      requestBuilder: OjpRequestBuilder(clock: () => now),
      coordinateDecimals: 2,
    );
    await coarse.stopsNear(
      GeoPosition(latitude: 46.948834, longitude: 7.439136),
    );
    expect(transport.requests.single, contains('46.950000'));
  });

  test('departures liefert sortierte Abfahrten', () async {
    transport.response = fixture('ser_bern.xml');
    final deps = await client.departures('8507000', maxResults: 10);
    expect(deps, hasLength(5));
    expect(deps.first.lineName, 'IC 1');
    expect(
      transport.requests.single,
      contains('<siri:StopPointRef>8507000</siri:StopPointRef>'),
    );
    expect(
      transport.requests.single,
      contains('<DepArrTime>2026-12-03T06:10:00Z</DepArrTime>'),
    );
  });

  test('Sprache wird an den Parser weitergegeben', () async {
    transport.response = fixture('ser_bern.xml');
    final fr = OjpClient(transport: transport, language: 'fr');
    expect(fr.language, 'fr');
    final deps = await fr.departures('8507000', from: now);
    expect(deps.first.destination, 'Zurich HB');
  });

  test('Transportfehler werden durchgereicht', () {
    transport.error = const OjpRateLimitException('429');
    expect(client.searchStops('Bern'), throwsA(isA<OjpRateLimitException>()));
  });

  test('Dienstfehler werden als OjpServiceException gemeldet', () {
    transport.response = fixture('ser_error.xml');
    expect(client.departures('1'), throwsA(isA<OjpServiceException>()));
  });

  test('Standardwerte', () {
    final c = OjpClient(transport: transport);
    expect(c.language, 'de');
    expect(c.coordinateDecimals, 3);
  });

  test(
    'stopEvents liefert Meldungen und fragt in der Client-Sprache',
    () async {
      final t = FakeTransport(fixture('real_ser_lugano_situations_it.xml'));
      final c = OjpClient(transport: t, language: 'it');
      final e = await c.stopEvents('ch:1:sloid:91603');
      expect(e.situations, hasLength(2));
      expect(e.departures, hasLength(4));
      expect(t.requests.single, contains('<siri:Language>it</siri:Language>'));
      t.response = fixture('real_lir_zuerich_hb.xml');
      await c.searchStops('Lugano');
      await c.stopsNear(GeoPosition(latitude: 46, longitude: 8.9));
      expect(t.requests.skip(1).every((r) => r.contains('>it<')), isTrue);
    },
  );
}
