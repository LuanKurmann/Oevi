import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/routines/application/routine_providers.dart';
import 'package:oevi/features/routines/application/routine_watcher.dart';
import 'package:oevi/features/routines/domain/quiet_hours.dart';
import 'package:oevi/features/routines/domain/routine.dart';
import 'package:oevi/features/routines/domain/routine_check.dart';
import 'package:oevi/features/routines/domain/routine_ports.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_routines.dart';

const _stop = Stop(id: 'fisch', name: 'Bern, Fischermätteli');

// Freitag, 4. Dezember 2026.
DateTime _at(int h, int m, {int day = 4}) => DateTime(2026, 12, day, h, m);

const _routine = Routine(
  id: 'r1',
  stop: _stop,
  name: 'Zur Arbeit',
  emoji: '💼',
  startMinute: 7 * 60 + 15,
  endMinute: 7 * 60 + 45,
);

Departure _dep(String id, int m, {int delay = 0, bool cancelled = false}) {
  final planned = _at(7, m).toUtc();
  return Departure(
    id: id,
    line: '17',
    mode: TransitMode.bus,
    destination: 'Bern Bahnhof',
    plannedTime: planned,
    estimatedTime: cancelled ? null : planned.add(Duration(minutes: delay)),
    cancelled: cancelled,
    plannedQuay: 'D',
    estimatedQuay: id == 'q' ? 'C' : null,
  );
}

DepartureBoard _board({Failure? stale}) => DepartureBoard(
  stopId: _stop.id,
  departures: [_dep('a', 20, delay: 4), _dep('b', 28, cancelled: true)],
  fetchedAt: _at(7, 5).toUtc(),
  staleBecause: stale,
);

class _MemorySent implements SentAlerts {
  final keys = <String>{};
  @override
  Set<String> load(DateTime now) => {...keys};
  @override
  Future<void> add(Iterable<String> k, DateTime now) async => keys.addAll(k);
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('de'));

  group('nächste Prüfung', () {
    test('im Fenster alle 5 Minuten, sonst zum nächsten Beginn', () {
      expect(nextCheckDelay([_routine], _at(7, 0)), routineCheckInterval);
      expect(
        nextCheckDelay([_routine], _at(6, 0)),
        const Duration(minutes: 45),
      );
      // Freitagabend → Montag 06:45.
      expect(
        nextCheckDelay([_routine], _at(20, 0)),
        const Duration(hours: 58, minutes: 45),
      );
      expect(
        nextCheckDelay([_routine.copyWith(notify: false)], _at(7, 0)),
        isNull,
      );
      expect(nextCheckDelay([], _at(7, 0)), isNull);
      expect(
        nextCheckDelay([_routine.copyWith(weekdays: {})], _at(7, 0)),
        isNull,
      );
      final early = _routine.copyWith(startMinute: 6 * 60 + 40);
      expect(
        nextCheckDelay([_routine, early], _at(5, 0)),
        const Duration(minutes: 70),
      );
    });
  });

  group('Texte', () {
    String body(RoutineAlert a) =>
        alertText(l10n, _routine, a, (_) => '07:20').body;

    test('je Art, mit Emoji im Titel', () {
      final delayed = _dep('a', 20, delay: 4);
      expect(
        alertText(
          l10n,
          _routine,
          RoutineAlert(
            kind: RoutineAlertKind.delay,
            key: 'k',
            departure: delayed,
          ),
          (_) => '07:20',
        ).title,
        '💼 Zur Arbeit',
      );
      expect(
        body(
          RoutineAlert(
            kind: RoutineAlertKind.delay,
            key: 'k',
            departure: delayed,
          ),
        ),
        '17 nach Bern Bahnhof, 07:20: 4 Min. später',
      );
      expect(
        body(
          RoutineAlert(
            kind: RoutineAlertKind.cancelled,
            key: 'k',
            departure: _dep('b', 20, cancelled: true),
          ),
        ),
        '17 nach Bern Bahnhof, 07:20 fällt aus.',
      );
      expect(
        body(
          RoutineAlert(
            kind: RoutineAlertKind.quayChange,
            key: 'k',
            departure: _dep('q', 20),
          ),
        ),
        '17 nach Bern Bahnhof, 07:20 fährt neu ab Gleis/Kante C.',
      );
      expect(
        body(
          const RoutineAlert(
            kind: RoutineAlertKind.disruption,
            key: 'k',
            disruption: Disruption(id: 's', title: 'Umleitung Bus 17'),
          ),
        ),
        'Umleitung Bus 17',
      );
      final plain = _routine.copyWith(clearEmoji: true);
      expect(
        alertText(
          l10n,
          plain,
          const RoutineAlert(
            kind: RoutineAlertKind.disruption,
            key: 'k',
            disruption: Disruption(id: 's', title: 'x'),
          ),
          (_) => '',
        ).title,
        'Zur Arbeit',
      );
    });
  });

  group('Prüflauf', () {
    late FakeRoutineNotifications notifications;
    late FakeRoutineScheduler scheduler;
    late _MemorySent sent;
    late List<String> loads;

    setUp(() {
      notifications = FakeRoutineNotifications();
      scheduler = FakeRoutineScheduler();
      sent = _MemorySent();
      loads = [];
    });

    Future<int> run(
      List<Routine> routines,
      DateTime now, {
      Result<DepartureBoard> Function()? board,
      QuietHours quiet = const QuietHours(enabled: false),
    }) => runRoutineCheck(
      quietHours: quiet,
      routines: routines,
      loadBoard: (id) async {
        loads.add(id);
        return board?.call() ?? Ok(_board());
      },
      sent: sent,
      notifications: notifications,
      scheduler: scheduler,
      l10n: l10n,
      now: now,
    );

    test('meldet Neues einmal und plant die nächste Prüfung', () async {
      expect(await run([_routine], _at(7, 5)), 2);
      expect(notifications.shown.map((n) => n.body), [
        '17 nach Bern Bahnhof, 07:20: 4 Min. später',
        '17 nach Bern Bahnhof, 07:28 fällt aus.',
      ]);
      expect(notifications.shown.first.payload, 'fisch');
      expect(notifications.shown.first.title, '💼 Zur Arbeit');
      expect(scheduler.scheduled, [routineCheckInterval]);
      // Zweiter Lauf: nichts Neues.
      expect(await run([_routine], _at(7, 10)), 0);
      expect(sent.keys, hasLength(2));
    });

    test('Ruhezeit: nichts zeigen, aber als erledigt merken', () async {
      const quiet = QuietHours(startMinute: 7 * 60, endMinute: 8 * 60);
      expect(await run([_routine], _at(7, 5), quiet: quiet), 0);
      expect(notifications.shown, isEmpty);
      expect(sent.keys, hasLength(2));
      expect(scheduler.scheduled, [routineCheckInterval]);
    });

    test('fragt nur beobachtete Routinen mit Benachrichtigungen ab', () async {
      final silent = _routine.copyWith(notify: false);
      expect(await run([silent], _at(7, 5)), 0);
      expect(await run([_routine], _at(12, 0)), 0);
      expect(loads, isEmpty);
      expect(scheduler.scheduled.last, isNotNull);
    });

    test('Fehler und veraltete Daten melden nichts', () async {
      expect(
        await run(
          [_routine],
          _at(7, 5),
          board: () => const Err(Failure.offline),
        ),
        0,
      );
      expect(
        await run(
          [_routine],
          _at(7, 5),
          board: () => Ok(_board(stale: Failure.offline)),
        ),
        0,
      );
      expect(notifications.shown, isEmpty);
      expect(loads, hasLength(2));
    });
  });

  test('echte Bausteine im Container (Demo-Fahrplan)', () async {
    final now = DateTime(2026, 7, 14, 10, 30);
    final routine = Routine(
      id: 'r',
      stop: DemoTransitGateway.stops.first,
      startMinute: 10 * 60,
      endMinute: 11 * 60,
    );
    SharedPreferences.setMockInitialValues({
      SharedPrefsRoutinesRepository.key: jsonEncode([routine.toJson()]),
    });
    final prefs = await SharedPreferences.getInstance();
    final notifications = FakeRoutineNotifications();
    final scheduler = FakeRoutineScheduler();
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => now),
        systemLanguageProvider.overrideWithValue('de'),
        transitGatewayProvider.overrideWithValue(
          DemoTransitGateway(clock: () => now, latency: Duration.zero),
        ),
        routineNotificationsProvider.overrideWithValue(notifications),
        routineSchedulerProvider.overrideWithValue(scheduler),
      ],
    );
    addTearDown(c.dispose);
    final shown = await c.read(routineCheckProvider)();
    expect(shown, notifications.shown.length);
    expect(scheduler.scheduled, [routineCheckInterval]);
    // Gesendetes ist gespeichert: ein zweiter Lauf meldet nichts mehr.
    expect(await c.read(routineCheckProvider)(), 0);
    await c.read(routineRescheduleProvider)();
    expect(scheduler.scheduled.last, routineCheckInterval);
    expect(c.read(appLocalizationsProvider).moreRoutines, 'Pendel-Routinen');
  });
}
