import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/features/journeys/application/journey_providers.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/features/stops/domain/stop.dart';

void main() {
  const a = Stop(id: 'a', name: 'A');
  const b = Stop(id: 'b', name: 'B');
  final t0 = DateTime.utc(2026, 12, 5, 7);

  RideLeg ride({
    int delay = 0,
    bool cancelled = false,
    bool notServiced = false,
    String? direction,
    List<String> ids = const [],
  }) => RideLeg(
    from: JourneyStop(
      name: 'A',
      stopId: 'a',
      plannedTime: t0,
      estimatedTime: t0.add(Duration(minutes: delay)),
      plannedQuay: '7',
      estimatedQuay: '8',
      notServiced: notServiced,
    ),
    to: JourneyStop(
      name: 'B',
      plannedTime: t0.add(const Duration(minutes: 20)),
    ),
    line: '17',
    mode: TransitMode.bus,
    destination: 'Bern',
    direction: direction,
    cancelled: cancelled,
    disruptionIds: ids,
  );

  test('Orte und Zeiten vergleichen', () {
    expect(
      const JourneyStopPlace(a),
      const JourneyStopPlace(Stop(id: 'a', name: 'x')),
    );
    expect(const JourneyStopPlace(a).hashCode, 'a'.hashCode);
    expect(const HerePlace(), const HerePlace());
    expect(const HerePlace().hashCode, 0);
    expect(const JourneyStopPlace(a), isNot(const HerePlace()));
    expect(const JourneyTime.now().isNow, isTrue);
    expect(JourneyTime.arriveAt(t0).arriveBy, isTrue);
    expect(JourneyTime.departAt(t0), JourneyTime.departAt(t0));
    expect(
      JourneyTime.departAt(t0).hashCode,
      JourneyTime.departAt(t0).hashCode,
    );
    expect(JourneyTime.departAt(t0), isNot(JourneyTime.arriveAt(t0)));
    const q = JourneyQuery(from: JourneyStopPlace(a), to: JourneyStopPlace(b));
    expect(
      q,
      const JourneyQuery(from: JourneyStopPlace(a), to: JourneyStopPlace(b)),
    );
    expect(q.hashCode, isNotNull);
    expect(q.isSamePlace, isFalse);
    expect(
      const JourneyQuery(from: HerePlace(), to: HerePlace()).isSamePlace,
      isTrue,
    );
  });

  test('Halt: Verspätung, Gleis', () {
    final r = ride(delay: 3);
    expect(r.from.delayMinutes, 3);
    expect(r.from.quay, '8');
    expect(r.from.quayChanged, isTrue);
    expect(r.to.delayMinutes, isNull);
    expect(r.to.quayChanged, isFalse);
    expect(r.to.time, t0.add(const Duration(minutes: 20)));
    expect(r.duration, const Duration(minutes: 17));
    expect(
      const RideLeg(
        from: JourneyStop(name: 'x'),
        to: JourneyStop(name: 'y'),
        line: '1',
        mode: TransitMode.tram,
        destination: 'Z',
      ).duration,
      Duration.zero,
    );
  });

  test('Richtung wie bei Abfahrten', () {
    expect(ride(direction: 'H').directionKey, '17|H');
    expect(ride().directionKey, '17|>Bern');
  });

  test('Verbindung: Umstiege, Ausfälle, Fussweg, Störungen', () {
    const walk = WalkLeg(
      from: JourneyStop(name: 'Standort'),
      to: JourneyStop(name: 'A'),
      duration: Duration(minutes: 4),
    );
    final j = Journey(
      id: 'j',
      legs: [
        walk,
        ride(ids: ['x']),
        ride(notServiced: true),
      ],
      departure: t0,
      arrival: t0.add(const Duration(minutes: 50)),
      plannedDeparture: t0.subtract(const Duration(minutes: 2)),
      plannedArrival: t0.add(const Duration(minutes: 50)),
    );
    expect(j.transfers, 1);
    expect(j.isBroken, isTrue);
    expect(j.disruptionIds, {'x'});
    expect(j.walkBefore, const Duration(minutes: 4));
    expect(j.departureDelay, 2);
    expect(j.arrivalDelay, 0);
    expect(j.duration, const Duration(minutes: 50));
    expect(ride(cancelled: true).isBroken, isTrue);
    final empty = Journey(
      id: 'e',
      legs: const [walk],
      departure: t0,
      arrival: t0,
      plannedDeparture: t0,
      plannedArrival: t0,
    );
    expect(empty.transfers, 0);
    expect(empty.firstRide, isNull);
  });

  test('Kennung der Haltestelle aus der Kante', () {
    expect(stopIdOf('ch:1:sloid:90014:0:4'), 'ch:1:sloid:90014');
    expect(stopIdOf('ch:1:sloid:90014'), 'ch:1:sloid:90014');
    expect(stopIdOf('8507000'), '8507000');
  });

  test('Formular', () {
    const f = JourneyForm(from: JourneyStopPlace(a), to: JourneyStopPlace(a));
    expect(f.query, isNull);
    expect(const JourneyForm().query, isNull);
    expect(
      const JourneyForm(from: JourneyStopPlace(a), to: HerePlace()).query,
      isNotNull,
    );
  });
}
