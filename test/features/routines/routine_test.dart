import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/routines/application/routines_controller.dart';
import 'package:oevi/features/routines/domain/routine.dart';
import 'package:oevi/features/routines/domain/routine_check.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _fisch = Stop(id: 'ch:1:sloid:90014', name: 'Bern, Fischermätteli');

/// Mo–Fr 07:15–07:45, nur Bus 17 Richtung Bern.
const _routine = Routine(
  id: 'r1',
  stop: _fisch,
  startMinute: 7 * 60 + 15,
  endMinute: 7 * 60 + 45,
  filter: DepartureFilter(directions: {'17|H'}),
);

// Freitag, 4. Dezember 2026 (Ortszeit des Tests).
DateTime _at(int h, int m, {int day = 4}) => DateTime(2026, 12, day, h, m);

Departure _dep(
  String id,
  int h,
  int m, {
  String line = '17',
  String direction = 'H',
  int delay = 0,
  bool cancelled = false,
  String? quay,
  String? newQuay,
  List<String> disruptions = const [],
}) {
  final planned = _at(h, m).toUtc();
  return Departure(
    id: id,
    line: line,
    mode: TransitMode.bus,
    destination: direction == 'H' ? 'Bern Bahnhof' : 'Köniz Weiermatt',
    direction: direction,
    plannedTime: planned,
    estimatedTime: cancelled ? null : planned.add(Duration(minutes: delay)),
    cancelled: cancelled,
    plannedQuay: quay,
    estimatedQuay: newQuay,
    disruptionIds: disruptions,
  );
}

DepartureBoard _board(List<Departure> list, {List<Disruption>? disruptions}) =>
    DepartureBoard(
      stopId: _fisch.id,
      departures: list,
      fetchedAt: _at(7, 0).toUtc(),
      disruptions: disruptions ?? const [],
    );

void main() {
  group('Routine', () {
    test('JSON hin und zurück, Gleichheit', () {
      final full = _routine.copyWith(
        name: 'Zur Arbeit',
        emoji: '💼',
        weekdays: {1, 3},
        delayThreshold: 5,
        notify: false,
        pausedOn: '2026-12-04',
      );
      for (final r in [_routine, full]) {
        final back = Routine.fromJson(r.toJson());
        expect(back, r);
        expect(back.hashCode, r.hashCode);
      }
      expect(full.title, 'Zur Arbeit');
      expect(_routine.title, 'Bern, Fischermätteli');
      expect(full.copyWith(clearName: true, clearEmoji: true).name, isNull);
      expect(_routine.toString(), contains('435–465'));
      expect(_routine == full, isFalse);
    });

    test('kaputtes JSON wirft, Unsinn wird begrenzt', () {
      final ok = _routine.toJson();
      for (final broken in [
        <String, Object?>{},
        {...ok, 'start': 500, 'end': 400},
        {...ok, 'end': 2000},
        {...ok, 'start': -1},
        {...ok, 'stop': 'x'},
      ]) {
        expect(() => Routine.fromJson(broken), throwsFormatException);
      }
      final odd = Routine.fromJson({
        ...ok,
        'days': const [0, 3, 'x', 9],
        'delay': 99,
        'filter': 'kaputt',
      });
      expect(odd.weekdays, {3});
      expect(odd.delayThreshold, 30);
      expect(odd.filter, DepartureFilter.none);
      final defaults = Routine.fromJson({...ok}..remove('days'));
      expect(defaults.weekdays, Routine.workdays);
    });

    test('Phasen über den Tag', () {
      expect(_routine.phaseAt(_at(6, 44)), RoutinePhase.idle);
      expect(_routine.phaseAt(_at(6, 45)), RoutinePhase.soon);
      expect(_routine.phaseAt(_at(7, 15)), RoutinePhase.active);
      expect(_routine.phaseAt(_at(7, 44)), RoutinePhase.active);
      expect(_routine.phaseAt(_at(7, 45)), RoutinePhase.done);
      // Samstag: frei.
      expect(_routine.phaseAt(_at(7, 20, day: 5)), RoutinePhase.idle);
      expect(_routine.isWatchedAt(_at(7, 0)), isTrue);
      expect(_routine.isWatchedAt(_at(8, 0)), isFalse);
    });

    test('heute pausiert („Homeoffice“), morgen wieder', () {
      final paused = _routine.pausedFor(_at(6, 0), paused: true);
      expect(paused.pausedOn, '2026-12-04');
      expect(paused.phaseAt(_at(7, 20)), RoutinePhase.idle);
      expect(paused.runsOn(_at(7, 20, day: 7)), isTrue);
      expect(paused.pausedFor(_at(6, 0), paused: false).pausedOn, isNull);
    });

    test('nächster Prüfbeginn: überspringt Wochenende und Pause', () {
      expect(_routine.nextWatchStart(_at(6, 0)), _at(6, 45));
      expect(_routine.nextWatchStart(_at(7, 0)), _at(7, 0));
      // Freitag nach dem Fenster → Montag.
      expect(_routine.nextWatchStart(_at(9, 0)), _at(6, 45, day: 7));
      final paused = _routine.pausedFor(_at(6, 0), paused: true);
      expect(paused.nextWatchStart(_at(6, 0)), _at(6, 45, day: 7));
      expect(_routine.copyWith(weekdays: {}).nextWatchStart(_at(6, 0)), isNull);
    });

    test('dayKey mit führenden Nullen', () {
      expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
    });
  });

  group('Prüfung (Konzept §5.7)', () {
    final disruption = Disruption(
      id: 'sx1',
      title: 'Umleitung Bus 17',
      validity: [(start: _at(6, 0).toUtc(), end: null)],
    );
    final later = Disruption(
      id: 'sx2',
      title: 'Bauarbeiten ab Montag',
      validity: [(start: _at(6, 0, day: 7).toUtc(), end: null)],
    );
    final board = _board(
      [
        _dep('a', 7, 18, delay: 4, quay: 'D', newQuay: 'C'),
        _dep('b', 7, 20, direction: 'R', cancelled: true), // falsche Richtung
        _dep('c', 7, 28, cancelled: true, disruptions: ['sx1', 'sx2']),
        _dep('d', 7, 38, delay: 1),
        _dep('e', 7, 50, cancelled: true), // nach dem Fenster
      ],
      disruptions: [disruption, later],
    );

    test('meldet Verspätung, Gleiswechsel, Ausfall und Störung', () {
      final alerts = checkRoutine(_routine, board, _at(7, 5));
      expect(alerts.map((a) => (a.kind, a.key)), [
        (RoutineAlertKind.delay, 'a|delay|1'),
        (RoutineAlertKind.quayChange, 'a|quay|C'),
        (RoutineAlertKind.cancelled, 'c|cancelled'),
        (RoutineAlertKind.disruption, 'disruption|sx1'),
      ]);
      expect(alerts.last.departure!.id, 'c');
      expect(alerts.last.disruption!.title, 'Umleitung Bus 17');
      expect(alerts.first.toString(), contains('delay'));
      expect(
        alerts.first,
        const RoutineAlert(kind: RoutineAlertKind.delay, key: 'a|delay|1'),
      );
      expect(alerts.first.hashCode, alerts.first.hashCode);
    });

    test('dieselbe Meldung nur einmal, wachsende Verspätung erneut', () {
      final first = checkRoutine(_routine, board, _at(7, 5));
      final sent = {for (final a in first) sentKey(_routine, a)};
      expect(
        checkRoutine(_routine, board, _at(7, 6), alreadySent: sent),
        isEmpty,
      );
      final worse = _board([_dep('a', 7, 18, delay: 7)]);
      expect(
        checkRoutine(
          _routine,
          worse,
          _at(7, 6),
          alreadySent: sent,
        ).map((a) => a.key),
        ['a|delay|2'],
      );
    });

    test('Ampel: grün, gelb, rot, unbekannt', () {
      RoutineLight light(List<Departure> list, {List<Disruption>? dis}) =>
          routineStatus(
            _routine,
            _board(list, disruptions: dis),
            _at(7, 5),
          ).light;
      expect(light([_dep('x', 7, 20)]), RoutineLight.green);
      expect(light([_dep('x', 7, 20, delay: 3)]), RoutineLight.yellow);
      expect(
        light([_dep('x', 7, 20, cancelled: true), _dep('y', 7, 30)]),
        RoutineLight.red,
      );
      expect(light([_dep('x', 7, 20, cancelled: true)]), RoutineLight.red);
      const severe = Disruption(id: 's', title: 'Unterbruch', severe: true);
      expect(
        light(
          [
            _dep('x', 7, 20, disruptions: ['s']),
          ],
          dis: [severe],
        ),
        RoutineLight.red,
      );
      expect(light([]), RoutineLight.unknown);
      final status = routineStatus(_routine, board, _at(7, 5));
      expect(status.next!.id, 'a');
      expect(status.departures.map((d) => d.id), ['a', 'c', 'd']);
    });
  });

  group('Speicher und Controller', () {
    late ProviderContainer c;
    late SharedPreferences prefs;
    var now = _at(6, 0);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      now = _at(6, 0);
      c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(c.dispose);
    });

    test('anlegen, ändern, pausieren, entfernen, rückgängig', () async {
      final ctrl = c.read(routinesProvider.notifier);
      final id = ctrl.newId();
      await ctrl.save(_routine.copyWith().copyWithId(id));
      expect(c.read(routinesProvider).single.id, id);
      await ctrl.save(c.read(routinesProvider).single.copyWith(name: 'Arbeit'));
      expect(c.read(routinesProvider).single.title, 'Arbeit');
      await ctrl.pauseToday(id, paused: true);
      expect(c.read(routinesProvider).single.pausedOn, '2026-12-04');
      // Neu geladen aus dem Speicher.
      expect(
        SharedPrefsRoutinesRepository(prefs).load().single.pausedOn,
        '2026-12-04',
      );
      final removed = await ctrl.remove(id);
      expect(c.read(routinesProvider), isEmpty);
      expect(await ctrl.remove(id), isNull);
      await ctrl.restore(removed!.$1, removed.$2);
      await ctrl.restore(removed.$1, removed.$2);
      expect(c.read(routinesProvider), hasLength(1));
      // Eindeutige Kennungen, auch im selben Moment.
      await ctrl.save(_routine.copyWithId(ctrl.newId()));
      expect(
        ctrl.newId(),
        isNot(anyOf(c.read(routinesProvider).map((r) => r.id))),
      );
    });

    test('gesendete Meldungen: merken und nach zwei Tagen vergessen', () async {
      final sent = c.read(sentAlertsProvider);
      expect(sent.load(now), isEmpty);
      await sent.add(['r1|a|cancelled'], now);
      await sent.add(['r1|b|cancelled'], now.add(const Duration(days: 1)));
      expect(sent.load(now.add(const Duration(days: 1))), {
        'r1|a|cancelled',
        'r1|b|cancelled',
      });
      expect(sent.load(now.add(const Duration(days: 2, hours: 1))), {
        'r1|b|cancelled',
      });
      await prefs.setString(SharedPrefsSentAlerts.key, 'kaputt');
      expect(sent.load(now), isEmpty);
      await prefs.setString(SharedPrefsSentAlerts.key, '[1]');
      expect(sent.load(now), isEmpty);
    });

    test('beobachtete Routinen: laufende zuerst', () {
      final a = _routine.copyWithId('a');
      const b = Routine(
        id: 'b',
        stop: _fisch,
        startMinute: 7 * 60 + 25,
        endMinute: 8 * 60,
      );
      const c2 = Routine(
        id: 'c',
        stop: _fisch,
        startMinute: 7 * 60,
        endMinute: 7 * 60 + 30,
      );
      expect(watchedRoutines([b, a, c2], _at(7, 20)).map((r) => r.id), [
        'c',
        'a',
        'b',
      ]);
      expect(watchedRoutines([a], _at(12, 0)), isEmpty);
    });
  });
}

extension on Routine {
  Routine copyWithId(String id) => Routine.fromJson({...toJson(), 'id': id});
}
