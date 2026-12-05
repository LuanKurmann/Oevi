import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/journeys/data/demo_journey_planner.dart';
import 'package:oevi/features/journeys/data/ojp_journey_planner.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';
import 'package:ojp_client/ojp_client.dart'
    show OjpClient, OjpRateLimitException, OjpTransport;

import '../../helpers/pump_app.dart';

class _Transport implements OjpTransport {
  new(this.reply);
  final Future<String> Function() reply;
  final requests = <String>[];

  @override
  Future<String> send(String requestXml) {
    requests.add(requestXml);
    return reply();
  }
}

String _fixture(String name) =>
    File('packages/ojp_client/test/fixtures/$name').readAsStringSync();

ResolvedPlace _stop(Stop s) => (name: s.name, stop: s, position: null);

void main() {
  final recorded = DateTime.utc(2026, 12, 5, 17, 45);
  const fisch = Stop(id: 'ch:1:sloid:90014', name: 'Bern, Fischermätteli');
  const zh = Stop(id: 'ch:1:sloid:3000', name: 'Zürich HB');

  group('OJP', () {
    test('übersetzt Verbindungen, Störungen und Kanten', () async {
      final t = _Transport(
        () async => _fixture('real_trip_fischermaetteli_zuerich.xml'),
      );
      final planner = OjpJourneyPlanner(
        OjpClient(transport: t),
        clock: () => recorded,
      );
      final r = (await planner.plan(
        from: _stop(fisch),
        to: _stop(zh),
        time: const .now(),
      )).valueOrNull!;
      expect(t.requests.single, contains('ch:1:sloid:90014'));
      expect(r.journeys, hasLength(4));
      expect(r.disruptions, hasLength(1));
      final j = r.journeys[1];
      expect(j.disruptionIds, {r.disruptions.single.id});
      final bus = j.firstRide!;
      expect(bus.line, '17');
      expect(bus.mode, TransitMode.bus);
      expect(bus.from.stopId, 'ch:1:sloid:90014');
      expect(bus.directionKey, startsWith('17|'));
      expect(j.legs[1], isA<WalkLeg>());
      expect(j.transfers, 1);
    });

    test('Position statt Haltestelle, Ankunftszeit', () async {
      final t = _Transport(() async => _fixture('real_trip_geo_arrive.xml'));
      final planner = OjpJourneyPlanner(OjpClient(transport: t));
      final r = await planner.plan(
        from: (
          name: 'Standort',
          stop: null,
          position: const GeoPoint(46.94712, 7.44456),
        ),
        to: _stop(zh),
        time: JourneyTime.arriveAt(DateTime.utc(2026, 12, 5, 18)),
      );
      expect(r.valueOrNull!.journeys.first.walkBefore.inMinutes, 10);
      expect(t.requests.single, contains('7.445000'));
      expect(t.requests.single, contains('<DepArrTime>2026-12-05T18:00:00Z'));
    });

    test('Fehler werden zu Failure', () async {
      final planner = OjpJourneyPlanner(
        OjpClient(
          transport: _Transport(
            () async => throw const OjpRateLimitException('x'),
          ),
        ),
      );
      final r = await planner.plan(
        from: _stop(fisch),
        to: _stop(zh),
        time: const .now(),
      );
      expect(r, isA<Err<JourneyResults>>());
      expect((r as Err).failure, Failure.rateLimited);
    });
  });

  group('Demo', () {
    final planner = DemoJourneyPlanner(
      clock: () => fixedNow,
      latency: Duration.zero,
    );

    test('Fernverkehr mit Zubringer und Anschluss', () async {
      final r = (await planner.plan(
        from: _stop(demoStop('Bern, Zytglogge')),
        to: _stop(demoStop('Zürich, Bellevue')),
        time: const .now(),
      )).valueOrNull!;
      expect(r.journeys, hasLength(DemoJourneyPlanner.count));
      final j = r.journeys.first;
      expect(j.transfers, 2);
      expect(j.departure.isAfter(fixedNow), isTrue);
      expect(j.rides.map((l) => l.mode), contains(TransitMode.train));
      // Zweite Verbindung: 2 Minuten Verspätung.
      expect(r.journeys[1].departureDelay, 2);
      for (var i = 1; i < r.journeys.length; i++) {
        expect(
          r.journeys[i].plannedDeparture.difference(
            r.journeys[i - 1].plannedDeparture,
          ),
          const Duration(minutes: 30),
        );
      }
    });

    test('in der Stadt direkt; Standort mit Fussweg; Ankunft', () async {
      final r = (await planner.plan(
        from: (name: 'Standort', stop: null, position: zurichPosition),
        to: _stop(demoStop('Zürich HB')),
        time: JourneyTime.arriveAt(fixedNow.add(const Duration(hours: 2))),
      )).valueOrNull!;
      final j = r.journeys.last;
      expect(j.legs.first, isA<WalkLeg>());
      expect(j.walkBefore, const Duration(minutes: 6));
      expect(j.transfers, 0);
      expect(
        j.arrival.isAfter(fixedNow.add(const Duration(hours: 2))),
        isFalse,
      );
      final back = (await planner.plan(
        from: _stop(demoStop('Zürich HB')),
        to: (name: 'Standort', stop: null, position: zurichPosition),
        time: JourneyTime.departAt(fixedNow),
      )).valueOrNull!;
      expect(back.journeys.first.legs.last, isA<WalkLeg>());
    });

    test('unbekannte Haltestelle: nichts', () async {
      final r = await planner.plan(
        from: _stop(fisch),
        to: _stop(zh),
        time: const .now(),
      );
      expect(r.valueOrNull!.journeys, isEmpty);
      final none = await planner.plan(
        from: (name: 'x', stop: null, position: null),
        to: _stop(demoStop('Bern')),
        time: const .now(),
      );
      expect(none.valueOrNull!.journeys, isEmpty);
    });

    test('Störungen der Demo hängen an der letzten Fahrt', () async {
      // Demo-Störungen gibt es u. a. für Zürich HB.
      final withDisruption = [
        for (final s in DemoTransitGateway.stops)
          if ((await planner.plan(
            from: _stop(demoStop('Bern')),
            to: _stop(s),
            time: const .now(),
          )).valueOrNull!.disruptions.isNotEmpty)
            s,
      ];
      expect(withDisruption, isNotEmpty);
      final r = (await planner.plan(
        from: _stop(demoStop('Bern')),
        to: _stop(withDisruption.first),
        time: const .now(),
      )).valueOrNull!;
      expect(r.journeys.first.rides.last.disruptionIds, isNotEmpty);
    });

    test('mit Wartezeit', () async {
      final slow = DemoJourneyPlanner(
        clock: () => fixedNow,
        latency: const Duration(milliseconds: 1),
      );
      final r = await slow.plan(
        from: _stop(demoStop('Bern')),
        to: _stop(demoStop('Zürich HB')),
        time: const .now(),
      );
      expect(r.valueOrNull!.journeys, isNotEmpty);
    });
  });
}

const zurichPosition = GeoPoint(47.3725, 8.5428);
