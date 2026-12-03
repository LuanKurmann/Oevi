import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/data/ojp_transit_gateway.dart';
import 'package:ojp_client/ojp_client.dart';

class _FakeTransport implements OjpTransport {
  new(this.reply);
  final Future<String> Function() reply;
  int calls = 0;

  @override
  Future<String> send(String requestXml) {
    calls++;
    return reply();
  }
}

String _fixture(String name) =>
    File('packages/ojp_client/test/fixtures/$name').readAsStringSync();

OjpTransitGateway _gateway(Future<String> Function() reply) =>
    OjpTransitGateway(OjpClient(transport: _FakeTransport(reply)));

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
    final list = (await g.departures('8507000')).valueOrNull!;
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
}
