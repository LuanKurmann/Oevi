import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/router.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/routines/application/routines_controller.dart';
import 'package:oevi/features/routines/domain/routine.dart';
import 'package:oevi/features/routines/presentation/routine_card.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';

import '../../helpers/fake_routines.dart';
import '../../helpers/pump_app.dart';

Map<String, Object> routinePrefs(List<Routine> routines) => {
  SharedPrefsRoutinesRepository.key: jsonEncode([
    for (final r in routines) r.toJson(),
  ]),
};

void main() {
  // fixedNow: Dienstag, 14. Juli 2026, 10:30.
  final basel = demoStop('Basel SBB');
  final routine = Routine(
    id: 'r1',
    stop: basel,
    name: 'Zur Arbeit',
    emoji: '💼',
    startMinute: 10 * 60 + 15,
    endMinute: 11 * 60 + 30,
    filter: const DepartureFilter(directions: {'8|H'}),
  );

  Future<void> openRoutines(WidgetTester tester, ProviderContainer c) async {
    c.read(routerProvider).go(Routes.routines);
    await settle(tester);
  }

  testWidgets('aus der Tafel: Richtung bleibt, Name und Tage wählen', (
    tester,
  ) async {
    final c = await pumpOeviApp(
      tester,
      prefs: favoritePrefs([
        Favorite(
          stop: basel,
          emoji: '🏠',
          filter: const DepartureFilter(directions: {'8|H'}),
        ),
      ]),
    );
    c.read(routerProvider).go(Routes.todayStop(basel), extra: basel);
    await settle(tester);

    await tester.tap(find.byTooltip('Als Routine speichern'));
    await settle(tester);
    expect(find.text('Neue Routine'), findsOneWidget);
    expect(find.text('8\u00a0→ Weil am Rhein'), findsOneWidget);
    expect(find.text('Ab 07:00'), findsOneWidget);

    // Zeit wählen: Dialog bestätigen übernimmt die Zeit.
    await tester.tap(find.text('Ab 07:00'));
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);

    await tester.enterText(find.byType(TextField), '  Zur Arbeit ');
    // Samstag dazu.
    await tester.tap(find.widgetWithText(FilterChip, 'Sa'));
    await settle(tester);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, '5′'));
    await tester.tap(find.widgetWithText(ChoiceChip, '5′'));
    await tester.tap(find.text('Speichern'));
    await settle(tester);

    final saved = c.read(routinesProvider).single;
    expect(saved.title, 'Zur Arbeit');
    expect(saved.emoji, '🏠');
    expect(saved.filter.directions, {'8|H'});
    expect(saved.weekdays, {...Routine.workdays, DateTime.saturday});
    expect(saved.delayThreshold, 5);
    expect((saved.startMinute, saved.endMinute), (420, 450));
    expect(find.text('Routine gespeichert'), findsOneWidget);
  });

  testWidgets('ohne Tage nicht speichern, Abbrechen verwirft', (tester) async {
    final c = await pumpOeviApp(
      tester,
      prefs: favoritePrefs([Favorite(stop: basel)]),
    );
    await openRoutines(tester, c);
    expect(find.text('Noch keine Routine'), findsOneWidget);

    await tester.tap(find.text('Neue Routine'));
    await settle(tester);
    expect(find.text('Für welche Haltestelle?'), findsOneWidget);
    await tester.tap(find.text('Basel SBB'));
    await settle(tester);

    for (final day in ['Mo', 'Di', 'Mi', 'Do', 'Fr']) {
      await tester.tap(find.widgetWithText(FilterChip, day));
    }
    await tester.tap(find.text('Speichern'));
    await settle(tester);
    expect(find.text('Wähle mindestens einen Tag.'), findsOneWidget);
    expect(c.read(routinesProvider), isEmpty);

    // Benachrichtigungen aus: keine Schwelle mehr.
    await tester.ensureVisible(find.byType(SwitchListTile));
    await tester.tap(find.byType(SwitchListTile));
    await settle(tester);
    expect(find.widgetWithText(ChoiceChip, '5′'), findsNothing);

    await tester.tap(find.byTooltip('Abbrechen'));
    await settle(tester);
    expect(c.read(routinesProvider), isEmpty);
    expect(find.text('Noch keine Routine'), findsOneWidget);
  });

  testWidgets('Liste: bearbeiten, löschen, rückgängig', (tester) async {
    final c = await pumpOeviApp(
      tester,
      prefs: {
        ...favoritePrefs([Favorite(stop: basel)]),
        ...routinePrefs([
          routine,
          routine.copyWith().toJsonRoundTrip(id: 'r2', notify: false),
        ]),
      },
    );
    await openRoutines(tester, c);
    expect(find.text('Zur Arbeit'), findsNWidgets(2));
    expect(find.textContaining('Mo–Fr · 10:15–11:30'), findsNWidgets(2));
    expect(find.byIcon(Icons.notifications_off_outlined), findsOneWidget);

    await tester.tap(find.text('Zur Arbeit').first);
    await settle(tester);
    expect(find.text('Routine bearbeiten'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Routine löschen'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Routine löschen'));
    await settle(tester);
    expect(c.read(routinesProvider).map((r) => r.id), ['r2']);
    await tester.tap(find.text('Rückgängig'));
    await settle(tester);
    expect(c.read(routinesProvider).map((r) => r.id), ['r1', 'r2']);

    // Neue Routine über den Knopf unten.
    await tester.tap(find.text('Neue Routine'));
    await settle(tester);
    await tester.tap(find.text('Andere Haltestelle suchen'));
    await settle(tester);
    expect(
      c.read(routerProvider).routerDelegate.currentConfiguration.uri.path,
      Routes.search,
    );
  });

  testWidgets('ohne Favoriten führt „Neue Routine“ zur Suche', (tester) async {
    final c = await pumpOeviApp(tester);
    await openRoutines(tester, c);
    await tester.tap(find.text('Neue Routine'));
    await settle(tester);
    expect(
      c.read(routerProvider).routerDelegate.currentConfiguration.uri.path,
      Routes.search,
    );
  });

  testWidgets('Heute: laufende Routine mit Ampel, heute pausieren', (
    tester,
  ) async {
    final c = await pumpOeviApp(tester, prefs: routinePrefs([routine]));
    expect(find.text('Deine Routinen'), findsOneWidget);
    expect(find.byType(RoutineCard), findsOneWidget);
    expect(find.text('Unterwegs bis 11:30'), findsOneWidget);
    expect(
      find.textContaining(
        RegExp('Alles pünktlich|Verspätung oder Änderung|Ausfall'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Heute nicht'));
    await settle(tester);
    expect(find.text('Heute pausiert'), findsOneWidget);
    expect(c.read(routinesProvider).single.pausedOn, '2026-07-14');
    await tester.tap(find.text('Doch fahren'));
    await settle(tester);
    expect(c.read(routinesProvider).single.pausedOn, isNull);

    // Antippen öffnet die Tafel, langes Drücken den Editor.
    await tester.longPress(find.byType(RoutineCard));
    await settle(tester);
    expect(find.text('Routine bearbeiten'), findsOneWidget);
    await tester.tap(find.byTooltip('Abbrechen'));
    await settle(tester);
    await tester.tap(find.byType(RoutineCard));
    await settle(tester);
    expect(find.text('Basel SBB'), findsWidgets);
  });

  testWidgets('Heute: bald und ausserhalb des Fensters', (tester) async {
    final soon = routine.copyWith(startMinute: 10 * 60 + 45);
    await pumpOeviApp(tester, prefs: routinePrefs([soon]));
    expect(find.text('Gleich geht’s los · ab 10:45'), findsOneWidget);
  });

  testWidgets('Heute: keine Karte ausserhalb des Fensters', (tester) async {
    final later = routine.copyWith(startMinute: 18 * 60, endMinute: 19 * 60);
    await pumpOeviApp(tester, prefs: routinePrefs([later]));
    expect(find.text('Deine Routinen'), findsNothing);
  });

  testWidgets('Ruhezeit ein- und ausschalten, Zeiten ändern', (tester) async {
    final c = await pumpOeviApp(tester, prefs: routinePrefs([routine]));
    await openRoutines(tester, c);
    expect(
      find.text('Keine Benachrichtigungen von 22:00 bis 06:00'),
      findsOneWidget,
    );
    await tester.tap(find.text('Zeiten ändern'));
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(c.read(quietHoursProvider).enabled, isTrue);

    await tester.tap(find.text('Ruhezeit'));
    await settle(tester);
    expect(c.read(quietHoursProvider).enabled, isFalse);
    expect(find.text('Benachrichtigungen zu jeder Zeit'), findsOneWidget);
    expect(find.text('Zeiten ändern'), findsNothing);
  });

  testWidgets('Benachrichtigung antippen öffnet die Tafel', (tester) async {
    final notifications = FakeRoutineNotifications(launch: basel.id);
    final scheduler = FakeRoutineScheduler();
    final c = await pumpOeviApp(
      tester,
      prefs: {
        ...favoritePrefs([Favorite(stop: basel)]),
        ...routinePrefs([routine]),
      },
      notifications: notifications,
      scheduler: scheduler,
    );
    // Start über eine Benachrichtigung → Tafel; beim Start geplant.
    expect(
      c.read(routerProvider).routerDelegate.currentConfiguration.uri.path,
      '/heute/haltestelle/${Uri.encodeComponent(basel.id)}',
    );
    expect(scheduler.scheduled, [const Duration(minutes: 5)]);

    c.read(routerProvider).go(Routes.more);
    await settle(tester);
    notifications.tap(basel.id);
    await settle(tester);
    expect(
      c.read(routerProvider).routerDelegate.currentConfiguration.uri.path,
      startsWith('/heute/haltestelle/'),
    );

    // Routine geändert → neu geplant.
    await c.read(routinesProvider.notifier).remove('r1');
    await settle(tester);
    expect(scheduler.scheduled.last, isNull);
  });

  testWidgets('Erlaubnis verweigert: Hinweis statt „gespeichert“', (
    tester,
  ) async {
    final notifications = FakeRoutineNotifications(allowed: false);
    final c = await pumpOeviApp(
      tester,
      prefs: favoritePrefs([Favorite(stop: basel)]),
      notifications: notifications,
    );
    await openRoutines(tester, c);
    await tester.tap(find.text('Neue Routine'));
    await settle(tester);
    await tester.tap(find.text('Basel SBB'));
    await settle(tester);
    await tester.tap(find.text('Speichern'));
    await settle(tester);
    expect(notifications.permissionRequests, 1);
    expect(
      find.textContaining('Benachrichtigungen sind ausgeschaltet'),
      findsOneWidget,
    );
    expect(c.read(routinesProvider), hasLength(1));
  });
}

extension on Routine {
  Routine toJsonRoundTrip({required String id, required bool notify}) =>
      Routine.fromJson({...toJson(), 'id': id, 'notify': notify});
}
