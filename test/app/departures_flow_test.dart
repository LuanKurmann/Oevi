import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/departures/domain/departure_repository.dart';
import 'package:oevi/features/departures/presentation/departure_board_screen.dart';
import 'package:oevi/features/departures/presentation/departure_tile.dart';
import 'package:oevi/features/departures/presentation/direction_sheet.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/favorites/presentation/favorite_card.dart';
import 'package:oevi/features/stops/application/stop_providers.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:oevi/features/transit/domain/transit_gateway.dart';

import '../helpers/pump_app.dart';

/// Fahrplan, der immer mit [failure] scheitert (Suche optional).
class _FailingGateway implements TransitGateway {
  new(this.failure, {this.searchWorks = true});
  final Failure failure;
  final bool searchWorks;

  @override
  Future<Result<StopDepartures>> departures(String stopId) async =>
      Result.err(failure);

  @override
  Future<Result<List<Stop>>> searchStops(String query) async =>
      searchWorks ? Result.ok([demoStop('Bern')]) : Result.err(failure);

  @override
  Future<Result<List<Stop>>> stopsNear(
    GeoPoint position, {
    int radiusMeters = 1000,
  }) async => Result.err(failure);
}

Future<void> _search(WidgetTester tester, String query) async {
  await tester.tap(find.text('Suchen'));
  await settle(tester);
  await tester.enterText(find.byType(TextField), query);
  await tester.pump(const Duration(milliseconds: 400));
  await settle(tester);
}

Future<void> _openFromResults(WidgetTester tester, String name) async {
  await tester.tap(find.widgetWithText(ListTile, name));
  await settle(tester);
}

void main() {
  testWidgets('suchen, Tafel öffnen, Favorit speichern', (tester) async {
    final container = await pumpOeviApp(tester);
    await _search(tester, 'zür');
    expect(find.widgetWithText(ListTile, 'Zürich HB'), findsOneWidget);
    expect(find.textContaining('Demo-Fahrplan'), findsOneWidget);

    await _openFromResults(tester, 'Zürich HB');
    expect(find.byType(DepartureBoardScreen), findsOneWidget);
    expect(find.byType(DepartureTile), findsWidgets);

    await tester.tap(find.byTooltip('Als Favorit speichern'));
    await settle(tester);
    expect(container.read(isFavoriteProvider('8503000')), isTrue);
    expect(find.text('Zürich HB ist jetzt ein Favorit'), findsOneWidget);

    // Verlauf merkt sich die Haltestelle.
    expect(container.read(recentStopsProvider).first.name, 'Zürich HB');

    // Zurück und Favorit auf „Heute“.
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.tap(find.text('Heute'));
    await settle(tester);
    expect(find.byType(FavoriteCard), findsOneWidget);
    expect(find.text('Meine Haltestellen'), findsOneWidget);
  });

  testWidgets('Filter nach Verkehrsmittel wird beim Favoriten gemerkt', (
    tester,
  ) async {
    final container = await pumpOeviApp(
      tester,
      prefs: favoritePrefs([Favorite(stop: demoStop('Zürich HB'))]),
    );
    await tester.tap(find.byType(FavoriteCard));
    await settle(tester);

    await tester.ensureVisible(find.widgetWithText(FilterChip, 'Tram'));
    await tester.tap(find.widgetWithText(FilterChip, 'Tram'));
    await settle(tester);
    final tiles = tester.widgetList<DepartureTile>(find.byType(DepartureTile));
    expect(tiles.every((t) => t.departure.mode == TransitMode.tram), isTrue);
    expect(container.read(favoritesProvider).single.filter.modes, {
      TransitMode.tram,
    });

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Alle'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Alle'));
    await settle(tester);
    expect(container.read(favoritesProvider).single.filter.isActive, isFalse);
  });

  testWidgets('Richtung wählen: nur Tram 8 nach Weil am Rhein', (tester) async {
    final container = await pumpOeviApp(
      tester,
      prefs: favoritePrefs([
        Favorite(
          stop: demoStop('Basel SBB'),
          // Früher gewählt, gerade ohne Abfahrt.
          filter: const DepartureFilter(directions: {'99|H'}),
        ),
      ]),
    );
    await tester.tap(find.byType(FavoriteCard));
    await settle(tester);

    await tester.tap(find.widgetWithText(FilterChip, '1 Richtung'));
    await settle(tester);
    expect(find.text('In welche Richtung fährst du?'), findsOneWidget);
    expect(find.text('Gerade keine Abfahrt'), findsOneWidget);

    // Alte Auswahl weg, neue Richtung dazu.
    await tester.tap(find.text('Gerade keine Abfahrt'));
    await settle(tester);
    final weil = find.text('Richtung Weil am Rhein');
    await tester.scrollUntilVisible(
      weil,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(weil);
    await settle(tester);
    await tester.tap(find.text('Fertig'));
    await settle(tester);

    expect(container.read(favoritesProvider).single.filter.directions, {'8|H'});
    final tiles = tester.widgetList<DepartureTile>(find.byType(DepartureTile));
    expect(tiles, isNotEmpty);
    expect(
      tiles.every(
        (t) =>
            t.departure.line == '8' &&
            t.departure.destination == 'Weil am Rhein',
      ),
      isTrue,
    );

    // „Alle Richtungen“ hebt die Auswahl auf.
    await tester.tap(find.widgetWithText(FilterChip, '1 Richtung'));
    await settle(tester);
    await tester.tap(find.text('Alle Richtungen'));
    await settle(tester);
    await tester.tap(find.text('Fertig'));
    await settle(tester);
    expect(container.read(favoritesProvider).single.filter.isActive, isFalse);
    expect(find.widgetWithText(FilterChip, 'Richtung'), findsOneWidget);
  });

  testWidgets('Favorit bearbeiten: Richtung wählen und zurücksetzen', (
    tester,
  ) async {
    final container = await pumpOeviApp(
      tester,
      prefs: favoritePrefs([Favorite(stop: demoStop('Basel SBB'))]),
    );
    await tester.tap(find.byTooltip('Optionen für Basel SBB'));
    await settle(tester);
    await tester.tap(find.text('Bearbeiten'));
    await settle(tester);
    expect(find.text('Linien und Richtungen'), findsOneWidget);
    expect(find.text('Alle Abfahrten'), findsOneWidget);

    await tester.tap(find.text('Ändern'));
    await settle(tester);
    final weil = find.text('Richtung Weil am Rhein');
    await tester.scrollUntilVisible(
      weil,
      100,
      scrollable: find
          .descendant(
            of: find.byType(DirectionSheet),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    // Nicht hinter der Leiste mit „Fertig“.
    await tester.drag(
      find.byType(DirectionSheet),
      const Offset(0, -150),
      warnIfMissed: false,
    );
    await settle(tester);
    await tester.tap(weil);
    await settle(tester);
    await tester.tap(find.text('Fertig'));
    await settle(tester);
    expect(find.text('8\u00a0→ Weil am Rhein'), findsOneWidget);
    await tester.tap(find.text('Speichern'));
    await settle(tester);
    expect(container.read(favoritesProvider).single.filter.directions, {'8|H'});
    // Karte zeigt nur noch diese Richtung.
    final tiles = tester.widgetList<DepartureTile>(find.byType(DepartureTile));
    expect(
      tiles.every((t) => t.departure.destination == 'Weil am Rhein'),
      isTrue,
    );

    // Zurücksetzen im Dialog.
    await tester.tap(find.byTooltip('Optionen für Basel SBB'));
    await settle(tester);
    await tester.tap(find.text('Bearbeiten'));
    await settle(tester);
    await tester.tap(find.text('Filter zurücksetzen'));
    await settle(tester);
    await tester.tap(find.text('Speichern'));
    await settle(tester);
    expect(container.read(favoritesProvider).single.filter.isActive, isFalse);
  });

  testWidgets('Suchverlauf anzeigen und löschen', (tester) async {
    final container = await pumpOeviApp(
      tester,
      prefs: {
        SharedPrefsRecentStopsRepository.key: jsonEncode([
          demoStop('Chur').toJson(),
        ]),
      },
    );
    await tester.tap(find.text('Suchen'));
    await settle(tester);
    expect(find.text('Zuletzt gesucht'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Chur'));
    await settle(tester);
    expect(find.byType(DepartureBoardScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.tap(find.text('Verlauf löschen'));
    await settle(tester);
    expect(container.read(recentStopsProvider), isEmpty);
    expect(find.text('Wohin geht’s?'), findsOneWidget);
  });

  testWidgets('keine Treffer und Eingabe löschen', (tester) async {
    await pumpOeviApp(tester);
    await _search(tester, 'Xanadu');
    expect(find.text('Nichts gefunden'), findsOneWidget);
    await tester.tap(find.byTooltip('Eingabe löschen'));
    await settle(tester);
    expect(find.text('Wohin geht’s?'), findsOneWidget);
  });

  testWidgets('Suche: Fehler mit „Nochmals versuchen“', (tester) async {
    await pumpOeviApp(
      tester,
      overrides: [
        transitGatewayProvider.overrideWithValue(
          _FailingGateway(Failure.offline, searchWorks: false),
        ),
      ],
    );
    await _search(tester, 'Bern');
    expect(find.text('Funkloch'), findsOneWidget);
    await tester.tap(find.text('Nochmals versuchen'));
    await settle(tester);
    expect(find.text('Funkloch'), findsOneWidget);
  });

  testWidgets('Tafel: Fehler ohne Offline-Stand', (tester) async {
    await pumpOeviApp(
      tester,
      overrides: [
        transitGatewayProvider.overrideWithValue(
          _FailingGateway(Failure.serviceUnavailable),
        ),
      ],
    );
    await _search(tester, 'Bern');
    await _openFromResults(tester, 'Bern');
    expect(find.text('Fahrplan gestört'), findsOneWidget);
    await tester.tap(find.text('Nochmals versuchen'));
    await settle(tester);
    expect(find.text('Fahrplan gestört'), findsOneWidget);
  });

  testWidgets('Tafel: veralteter Stand mit Hinweis', (tester) async {
    final stop = demoStop('Bern');
    final board = DepartureBoard(
      stopId: stop.id,
      fetchedAt: fixedNow.toUtc().subtract(const Duration(minutes: 3)),
      departures: [
        Departure(
          id: 'x',
          line: '9',
          mode: TransitMode.tram,
          destination: 'Wabern',
          plannedTime: fixedNow.toUtc().add(const Duration(minutes: 4)),
          estimatedTime: fixedNow.toUtc().add(const Duration(minutes: 6)),
          plannedQuay: 'A',
          estimatedQuay: 'B',
          disruptionIds: const ['s1'],
        ),
        Departure(
          id: 'y',
          line: 'IC 1',
          mode: TransitMode.train,
          destination: 'Zürich HB',
          plannedTime: fixedNow.toUtc().add(const Duration(minutes: 90)),
          plannedQuay: '7',
          cancelled: true,
        ),
      ],
    );
    await pumpOeviApp(
      tester,
      prefs: {
        'departures.cache.v1.${stop.id}': jsonEncode(board.toJson()),
        ...favoritePrefs([Favorite(stop: stop, label: 'Zuhause', emoji: '🏠')]),
      },
      overrides: [
        transitGatewayProvider.overrideWithValue(
          _FailingGateway(Failure.offline),
        ),
      ],
    );
    // Karte zeigt den alten Stand.
    expect(find.text('Zuhause'), findsOneWidget);
    expect(find.text('Wabern'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_rounded), findsOneWidget);

    await tester.tap(find.byType(FavoriteCard));
    await settle(tester);
    expect(find.textContaining('Keine Verbindung'), findsOneWidget);
    expect(find.text('Gleisänderung'), findsOneWidget);
    expect(find.text('Störung'), findsOneWidget);
    expect(find.text('Fällt aus'), findsOneWidget);
    expect(find.text('+2′'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Tram 9 nach Wabern, in 6 Minuten')),
      findsOneWidget,
    );
  });

  testWidgets('nachts: leere Tafel mit schlafendem Övi', (tester) async {
    await pumpOeviApp(tester, now: DateTime(2026, 7, 14, 2, 30));
    await _search(tester, 'Chur');
    await _openFromResults(tester, 'Chur');
    expect(find.text('Gerade fährt hier nichts'), findsOneWidget);
  });

  testWidgets('Favoriten bearbeiten, sortieren, entfernen, rückgängig', (
    tester,
  ) async {
    final container = await pumpOeviApp(
      tester,
      prefs: favoritePrefs([
        Favorite(stop: demoStop('Bern')),
        Favorite(stop: demoStop('Chur')),
      ]),
    );
    List<String> ids() =>
        container.read(favoritesProvider).map((f) => f.stop.name).toList();

    // Bearbeiten: Name und Symbol.
    await tester.tap(find.byTooltip('Optionen für Bern'));
    await settle(tester);
    await tester.tap(find.text('Bearbeiten'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Zuhause');
    await tester.tap(find.text('🏠'));
    await tester.tap(find.text('Speichern'));
    await settle(tester);
    expect(container.read(favoritesProvider).first.title, 'Zuhause');
    expect(container.read(favoritesProvider).first.emoji, '🏠');

    // Abbrechen ändert nichts.
    await tester.tap(find.byTooltip('Optionen für Zuhause'));
    await settle(tester);
    await tester.tap(find.text('Bearbeiten'));
    await settle(tester);
    await tester.tap(find.text('Abbrechen'));
    await settle(tester);
    expect(container.read(favoritesProvider).first.title, 'Zuhause');

    // Nach unten und wieder nach oben.
    await tester.tap(find.byTooltip('Optionen für Zuhause'));
    await settle(tester);
    await tester.tap(find.text('Nach unten'));
    await settle(tester);
    expect(ids(), ['Chur', 'Bern']);
    await tester.tap(find.byTooltip('Optionen für Zuhause'));
    await settle(tester);
    await tester.tap(find.text('Nach oben'));
    await settle(tester);
    expect(ids(), ['Bern', 'Chur']);

    // Entfernen und rückgängig.
    await tester.tap(find.byTooltip('Optionen für Chur'));
    await settle(tester);
    await tester.tap(find.text('Favorit entfernen'));
    await settle(tester);
    expect(ids(), ['Bern']);
    await tester.tap(find.text('Rückgängig'));
    await settle(tester);
    expect(ids(), ['Bern', 'Chur']);
  });

  testWidgets('Stern auf der Tafel entfernt den Favoriten', (tester) async {
    final container = await pumpOeviApp(
      tester,
      prefs: favoritePrefs([Favorite(stop: demoStop('Chur'))]),
    );
    await tester.tap(find.byType(FavoriteCard));
    await settle(tester);
    await tester.tap(find.byTooltip('Favorit entfernen'));
    await settle(tester);
    expect(container.read(favoritesProvider), isEmpty);
    expect(find.text('Chur entfernt'), findsOneWidget);
    // Aktualisieren per Knopf.
    await tester.tap(find.byTooltip('Aktualisieren'));
    await settle(tester);
    expect(find.byType(DepartureTile), findsWidgets);
  });
}
