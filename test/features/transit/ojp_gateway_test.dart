import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/data/ojp_transit_gateway.dart';
import 'package:ojp_client/ojp_client.dart';

class _FakeTransport implements OjpTransport {
  new(this.reply);
  final Future<String> Function() reply;
  int calls = 0;
  final List<String> requests = [];

  @override
  Future<String> send(String requestXml) {
    calls++;
    requests.add(requestXml);
    return reply();
  }
}

String _fixture(String name) =>
    File('packages/ojp_client/test/fixtures/$name').readAsStringSync();

/// Zeitpunkt der aufgezeichneten Antworten (3.12.2026, ca. 12 Uhr).
final _recorded = DateTime.utc(2026, 12, 3, 11);

OjpTransitGateway _gateway(Future<String> Function() reply) =>
    OjpTransitGateway(
      OjpClient(transport: _FakeTransport(reply)),
      clock: () => _recorded,
    );

void main() {
  test('Haltestellensuche wird übersetzt', () async {
    final g = _gateway(() async => _fixture('lir_bern.xml'));
    final stops = (await g.searchStops('Bern')).valueOrNull!;
    expect(stops, isNotEmpty);
    expect(stops.first.name, contains('Bern'));
    expect((await g.searchStops('  ')).valueOrNull, isEmpty);
  });

  test('Abfahrten werden übersetzt', () async {
    final g = _gateway(() async => _fixture('ser_bern.xml'));
    final list = (await g.departures('8507000')).valueOrNull!.departures;
    expect(list, isNotEmpty);
    expect(list.first.line, isNotEmpty);
    expect(list.first.mode, isNot(TransitMode.other));
  });

  test('Fehler werden zu Failures', () async {
    final g = _gateway(() async => throw const OjpNetworkException('weg'));
    expect((await g.departures('1')).failureOrNull, Failure.offline);
    expect((await g.searchStops('Bern')).failureOrNull, Failure.offline);
  });

  test('Verkehrsmittel und Störungen', () {
    for (final m in TransportMode.values) {
      expect(modeFromOjp(m).name, m.name);
    }
    final d = departureFromOjp(
      Departure(
        journeyRef: 'j',
        lineName: '9',
        mode: TransportMode.tram,
        destination: 'Wabern',
        timetabledTime: DateTime.utc(2026),
        situationRefs: const ['s1'],
      ),
    );
    expect(d.hasDisruption, isTrue);
    final s = stopFromOjp(
      StopPlace(
        id: '1',
        name: 'A',
        position: GeoPosition(latitude: 46, longitude: 7),
        modes: const [TransportMode.bus],
      ),
    );
    expect((s.latitude, s.longitude), (46.0, 7.0));
    expect(s.modes, [TransitMode.bus]);
  });

  group('echte Antworten (Fixtures von opentransportdata.swiss)', () {
    test('Umkreissuche: gerundete Position, Haltestellen mit SLOID', () async {
      final transport = _FakeTransport(
        () async => _fixture('real_lir_geo_bellevue.xml'),
      );
      final g = OjpTransitGateway(OjpClient(transport: transport));
      final stops = (await g.stopsNear(const GeoPoint(47.3671234, 8.5449876)))
          .valueOrNull!;
      expect(stops.first.id, 'ch:1:sloid:76193');
      expect(stops.first.modes, [TransitMode.tram, TransitMode.bus]);
      expect(stops.map((s) => s.name), contains('Zürich Bellevue (See)'));
      // Datenschutz: Nur die auf 3 Stellen gerundete Position verlässt das
      // Gerät.
      final request = transport.requests.single;
      expect(request, contains('47.367000'));
      expect(request, contains('8.545000'));
      expect(request, isNot(contains('47.3671234')));
      expect(request, contains('<Radius>1000</Radius>'));
    });

    test('Umkreissuche ohne Treffer und mit Fehler', () async {
      final empty = _gateway(() async => _fixture('real_lir_geo_empty.xml'));
      expect(
        (await empty.stopsNear(const GeoPoint(46.55, 8))).valueOrNull,
        isEmpty,
      );
      final down = _gateway(() async => throw const OjpNetworkException('x'));
      expect(
        (await down.stopsNear(const GeoPoint(46.55, 8))).failureOrNull,
        Failure.offline,
      );
    });

    test('Schiffe und Bergbahnen mit lesbarem Liniennamen', () async {
      final ships = (await _gateway(
        () async => _fixture('real_ser_vitznau.xml'),
      ).departures('ch:1:sloid:8464')).valueOrNull!.departures;
      expect(ships.map((d) => (d.line, d.mode)).toSet(), {
        ('BAT', TransitMode.ship),
        ('CC', TransitMode.cogwheel),
      });
    });

    test('Gleis-Präzisierung ist keine Gleisänderung', () async {
      final list = (await _gateway(
        () async => _fixture('real_ser_zuerich_hb.xml'),
      ).departures('ch:1:sloid:3000')).valueOrNull!.departures;
      final s5 = list.firstWhere((d) => d.line == 'S5');
      expect((s5.plannedQuay, s5.estimatedQuay), ('43/44', '43'));
      expect(s5.quayChanged, isFalse);
      expect(s5.quay, '43');
    });

    test('Ausfall und Störung kommen in der App an', () async {
      final geneve = (await _gateway(
        () async => _fixture('real_ser_geneve.xml'),
      ).departures('ch:1:sloid:1008')).valueOrNull!.departures;
      expect(geneve.where((d) => d.cancelled), hasLength(1));
      final lugano = (await _gateway(
        () async => _fixture('real_ser_lugano_centro.xml'),
      ).departures('ch:1:sloid:91603')).valueOrNull!.departures;
      expect(lugano.where((d) => d.hasDisruption).map((d) => d.line), ['461']);
    });
  });

  test('Demo-Haltestellen fragen die echte API gar nicht erst', () async {
    final transport = _FakeTransport(() async => _fixture('ser_bern.xml'));
    final g = OjpTransitGateway(OjpClient(transport: transport));
    expect(
      (await g.departures('demo:bern-zytglogge')).failureOrNull,
      Failure.invalidData,
    );
    expect(transport.calls, 0);
  });
}
