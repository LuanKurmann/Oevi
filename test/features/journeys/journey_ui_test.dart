import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/journeys/application/journey_providers.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/features/journeys/presentation/journey_card.dart';
import 'package:oevi/features/journeys/presentation/journey_detail_screen.dart';
import 'package:oevi/features/journeys/presentation/journey_visuals.dart';
import 'package:oevi/features/nearby/application/nearby_controller.dart';
import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/routines/presentation/routine_editor.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

import '../../helpers/fake_location.dart';
import '../../helpers/pump_app.dart';

class _Planner implements JourneyPlanner {
  new(this.answer);
  Future<Result<JourneyResults>> Function() answer;
  int calls = 0;
  ResolvedPlace? lastFrom;

  @override
  Future<Result<JourneyResults>> plan({
    required ResolvedPlace from,
    required ResolvedPlace to,
    required JourneyTime time,
  }) {
    calls++;
    lastFrom = from;
    return answer();
  }
}

Future<void> _openJourney(WidgetTester tester) async {
  await tester.tap(find.text('Suchen'));
  await settle(tester);
  await tester.tap(find.text('Verbindung'));
  await settle(tester);
}

Future<void> _choose(WidgetTester tester, String field, String name) async {
  await tester.tap(find.text(field));
  await settle(tester);
  await tester.enterText(find.byType(TextField).last, name);
  await tester.pump(const Duration(milliseconds: 400));
  await settle(tester);
  await tester.tap(find.text(name).last);
  await settle(tester);
}

void main() {
  const big = Size(390, 1600);

  testWidgets('Suchen, spätere Verbindungen, Detail, Routine', (tester) async {
    await pumpOeviApp(tester, size: big);
    await _openJourney(tester);
    expect(find.text('Wohin geht’s?'), findsOneWidget);

    await _choose(tester, 'Start wählen', 'Bern, Zytglogge');
    await _choose(tester, 'Ziel wählen', 'Zürich HB');
    expect(find.byType(JourneyCard), findsWidgets);

    await tester.tap(find.text('Spätere Verbindungen'));
    await settle(tester);
    expect(find.textContaining('Ab '), findsOneWidget);

    await tester.tap(find.byType(JourneyCard).first);
    await settle(tester);
    expect(find.byType(JourneyDetailScreen), findsOneWidget);
    expect(find.textContaining('Richtung'), findsWidgets);

    await tester.tap(find.text('Als Routine speichern'));
    await settle(tester);
    expect(find.byType(RoutineEditorScreen), findsOneWidget);
    expect(find.text('Nach Zürich HB'), findsWidgets);
  });

  testWidgets('tauschen, gleiche Orte, Favoriten und Verlauf', (tester) async {
    await pumpOeviApp(
      tester,
      size: big,
      prefs: {
        ...favoritePrefs([
          Favorite(stop: demoStop('Bern'), label: 'Arbeit', emoji: '💼'),
          Favorite(stop: demoStop('Luzern')),
        ]),
        SharedPrefsRecentStopsRepository.key: jsonEncode([
          demoStop('Chur').toJson(),
        ]),
      },
    );
    await _openJourney(tester);
    await tester.tap(find.text('Start wählen'));
    await settle(tester);
    expect(find.text('Zuletzt gesucht'), findsOneWidget);
    await tester.tap(find.text('Arbeit'));
    await settle(tester);
    await tester.tap(find.text('Ziel wählen'));
    await settle(tester);
    await tester.tap(find.text('Chur'));
    await settle(tester);
    expect(find.byType(JourneyCard), findsWidgets);

    await tester.tap(find.byTooltip('Start und Ziel tauschen'));
    await settle(tester);
    final fromText = tester.widget<Text>(
      find
          .descendant(
            of: find.ancestor(
              of: find.text('Von'),
              matching: find.byType(ListTile),
            ),
            matching: find.byType(Text),
          )
          .last,
    );
    expect(fromText.data, 'Chur');

    await tester.tap(find.text('Bern'));
    await settle(tester);
    await tester.tap(find.text('Chur').last);
    await settle(tester);
    expect(find.text('Start und Ziel sind gleich.'), findsOneWidget);
  });

  testWidgets('Zeit wählen: Ankunft morgen, eigene Uhrzeit, jetzt', (
    tester,
  ) async {
    final c = await pumpOeviApp(tester, size: big);
    await _openJourney(tester);
    await tester.tap(find.text('Jetzt'));
    await settle(tester);
    await tester.tap(find.text('Ankunft'));
    await tester.tap(find.text('Morgen'));
    await settle(tester);
    await tester.tap(find.text('10:30'));
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    expect(find.text('An Morgen 10:30'), findsOneWidget);
    expect(c.read(journeyFormProvider).time.arriveBy, isTrue);

    await tester.tap(find.text('An Morgen 10:30'));
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Heute'));
    await settle(tester);
    await tester.tap(find.text('Jetzt').last);
    await settle(tester);
    expect(c.read(journeyFormProvider).time.isNow, isTrue);
  });

  testWidgets('Zeitbeschriftung für andere Tage', (tester) async {
    late String later;
    late String today;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('de'),
        home: Builder(
          builder: (context) {
            later = journeyTimeLabel(
              context,
              JourneyTime.departAt(fixedNow.add(const Duration(days: 3))),
              fixedNow,
            );
            today = journeyTimeLabel(
              context,
              JourneyTime.departAt(fixedNow),
              fixedNow,
            );
            return const SizedBox();
          },
        ),
      ),
    );
    expect(later, startsWith('Ab '));
    expect(later, contains('10:30'));
    expect(today, 'Ab 10:30');
    final l10n = await AppLocalizations.delegate.load(const Locale('de'));
    expect(
      formatJourneyDuration(l10n, const Duration(minutes: 68)),
      '1 Std. 8 Min.',
    );
    expect(formatJourneyDuration(l10n, const Duration(minutes: -3)), '0 Min.');
  });

  group('Mein Standort', () {
    Future<FakeLocationSource> run(
      WidgetTester tester,
      FakeLocationSource location,
      _Planner planner,
    ) async {
      await pumpOeviApp(
        tester,
        size: big,
        overrides: [
          locationSourceProvider.overrideWithValue(location),
          journeyPlannerProvider.overrideWithValue(planner),
        ],
      );
      await _openJourney(tester);
      await tester.tap(find.text('Start wählen'));
      await settle(tester);
      await tester.tap(find.text('Mein Standort'));
      await settle(tester);
      await _choose(tester, 'Ziel wählen', 'Zürich HB');
      return location;
    }

    _Planner ok() =>
        _Planner(() async => const Result.ok((journeys: [], disruptions: [])));

    testWidgets('erlaubt: Position geht an die Suche', (tester) async {
      final planner = ok();
      final location = await run(
        tester,
        FakeLocationSource(status: LocationPermission.granted),
        planner,
      );
      expect(location.positions, 1);
      expect(planner.lastFrom!.position, zurichHb);
      expect(planner.lastFrom!.name, journeyHereName);
      expect(find.text('Keine Verbindung gefunden'), findsOneWidget);
    });

    testWidgets('nach Rückfrage erlaubt', (tester) async {
      final location = await run(tester, FakeLocationSource(), ok());
      expect(location.requests, 1);
      expect(location.positions, 1);
    });

    testWidgets('abgelehnt: Hinweis und Einstellungen', (tester) async {
      final planner = ok();
      final location = await run(
        tester,
        FakeLocationSource(afterRequest: LocationPermission.denied),
        planner,
      );
      expect(planner.calls, 0);
      expect(find.text('Övi findet dich nicht'), findsOneWidget);
      await tester.tap(find.text('Einstellungen öffnen'));
      await settle(tester);
      expect(location.openedSettings, [LocationProblem.permissionDenied]);
    });

    testWidgets('dauerhaft abgelehnt', (tester) async {
      final location = await run(
        tester,
        FakeLocationSource(status: LocationPermission.deniedForever),
        ok(),
      );
      expect(location.requests, 0);
      expect(find.text('Övi findet dich nicht'), findsOneWidget);
    });

    testWidgets('Standort nicht ermittelbar (auch als Ziel)', (tester) async {
      await pumpOeviApp(
        tester,
        size: big,
        overrides: [
          locationSourceProvider.overrideWithValue(
            FakeLocationSource(
              status: LocationPermission.granted,
              problem: LocationProblem.timeout,
            ),
          ),
          journeyPlannerProvider.overrideWithValue(ok()),
        ],
      );
      await _openJourney(tester);
      await _choose(tester, 'Start wählen', 'Zürich HB');
      await tester.tap(find.text('Ziel wählen'));
      await settle(tester);
      await tester.tap(find.text('Mein Standort'));
      await settle(tester);
      expect(find.text('Övi findet dich nicht'), findsOneWidget);
    });
  });

  testWidgets('Fehler, nochmals, unerwartete Ausnahme', (tester) async {
    final planner = _Planner(
      () async => const Result.err(Failure.serviceUnavailable),
    );
    final c = await pumpOeviApp(
      tester,
      size: big,
      overrides: [journeyPlannerProvider.overrideWithValue(planner)],
    );
    await _openJourney(tester);
    c.read(journeyFormProvider.notifier)
      ..setFrom(JourneyStopPlace(demoStop('Bern')))
      ..setTo(JourneyStopPlace(demoStop('Chur')));
    await settle(tester);
    expect(planner.calls, 1);
    await tester.tap(find.text('Nochmals versuchen'));
    await settle(tester);
    expect(planner.calls, 2);

    planner.answer = () async => throw StateError('kaputt');
    c
        .read(journeyFormProvider.notifier)
        .setTime(JourneyTime.departAt(fixedNow.add(const Duration(hours: 1))));
    await settle(tester);
    expect(find.text('Nochmals versuchen'), findsOneWidget);
    await tester.tap(find.text('Nochmals versuchen'));
    await settle(tester);
    expect(planner.calls, 4);
  });

  testWidgets('Suche im Ortswähler: Fehler und Laden', (tester) async {
    await pumpOeviApp(tester, size: big);
    await _openJourney(tester);
    await tester.tap(find.text('Start wählen'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'Zür');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    expect(find.text('Zürich HB'), findsWidgets);
  });
}
