import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure_repository.dart';
import 'package:oevi/features/departures/presentation/departure_board_screen.dart';
import 'package:oevi/features/departures/presentation/departure_tile.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/disruptions/presentation/disruption_card.dart';
import 'package:oevi/features/disruptions/presentation/disruption_sheet.dart';
import 'package:oevi/features/disruptions/presentation/disruption_visuals.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/search/presentation/search_screen.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';
import 'package:oevi/features/transit/domain/transit_gateway.dart';

import '../../helpers/pump_app.dart';

/// Demo-Fahrplan, dessen Tafeln wahlweise scheitern oder warten.
class _Gateway implements TransitGateway {
  new({this.failure});
  Failure? failure;
  final _demo = DemoTransitGateway(
    clock: () => fixedNow,
    latency: Duration.zero,
  );

  @override
  Future<Result<StopDepartures>> departures(String stopId) async {
    if (failure case final f?) return Result.err(f);
    return await _demo.departures(stopId);
  }

  @override
  Future<Result<List<Stop>>> searchStops(String query) =>
      _demo.searchStops(query);

  @override
  Future<Result<List<Stop>>> stopsNear(
    GeoPoint position, {
    int radiusMeters = 1000,
  }) => _demo.stopsNear(position, radiusMeters: radiusMeters);
}

Map<String, Object> _favorites(List<String> names) =>
    favoritePrefs([for (final n in names) Favorite(stop: demoStop(n))]);

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await settle(tester);
}

void main() {
  testWidgets('ohne Favoriten: Einladung zur Suche', (tester) async {
    await pumpOeviApp(tester);
    await _openTab(tester, 'Störungen');
    expect(find.text('Noch nichts zu beobachten'), findsOneWidget);
    await tester.tap(find.text('Haltestelle suchen'));
    await settle(tester);
    expect(find.byType(SearchScreen), findsOneWidget);
  });

  testWidgets('Favoriten ohne Störung: alles im Lot', (tester) async {
    await pumpOeviApp(tester, prefs: _favorites(['Bern']));
    await _openTab(tester, 'Störungen');
    expect(find.text('Alles im Lot'), findsOneWidget);
    expect(find.byType(Badge), findsNothing);
  });

  testWidgets('Liste: laufende zuerst, betroffene Favoriten, Zahl am Tab', (
    tester,
  ) async {
    await pumpOeviApp(
      tester,
      prefs: _favorites(['Zürich HB', 'Bern, Zytglogge']),
    );
    // Eine laufende Störung (Umzug in Bern) → Zahl am Tab.
    expect(
      find.descendant(of: find.byType(Badge), matching: find.text('1')),
      findsWidgets,
    );
    await _openTab(tester, 'Störungen');
    final cards = tester.widgetList<DisruptionCard>(
      find.byType(DisruptionCard),
    );
    expect(cards.map((c) => c.disruption.id), ['demo:fest', 'demo:bau']);
    expect(find.text('Gilt jetzt · bis heute 22:00'), findsOneWidget);
    // 14.7.2026 ist ein Dienstag → Bauarbeiten ab Samstag, 18.7.
    expect(find.text('Geplant ab Sa. 18.7., 00:30'), findsOneWidget);
    expect(find.text('Betrifft Bern, Zytglogge'), findsOneWidget);
    expect(find.text('Betrifft Zürich HB'), findsOneWidget);
    expect(find.textContaining('nächsten Abfahrten'), findsOneWidget);

    await tester.tap(find.byType(DisruptionCard).first);
    await settle(tester);
    expect(find.byType(DisruptionDetail), findsOneWidget);
    expect(find.text('Veranstaltung'), findsOneWidget);
    expect(find.text('Geplant'), findsOneWidget);
    expect(find.text('Grund'), findsOneWidget);
    expect(find.text('Was heisst das?'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.drag(find.byType(DisruptionDetail), const Offset(0, -300));
      await settle(tester);
    }
    expect(find.text('Empfehlung'), findsOneWidget);
    expect(find.text('Betroffene Linien'), findsOneWidget);
    expect(find.text('Betroffene Haltestellen'), findsOneWidget);

    // Herunterziehen lädt neu, ohne Fehler.
    Navigator.of(tester.element(find.byType(DisruptionDetail))).pop();
    await settle(tester);
    await tester.fling(find.byType(ListView).first, const Offset(0, 400), 1000);
    await settle(tester);
    expect(find.byType(DisruptionCard), findsNWidgets(2));
  });

  testWidgets('Fahrplan nicht erreichbar → Fehler, dann erneut', (
    tester,
  ) async {
    final gateway = _Gateway(failure: Failure.offline);
    await pumpOeviApp(
      tester,
      prefs: _favorites(['Bern, Zytglogge']),
      overrides: [transitGatewayProvider.overrideWithValue(gateway)],
    );
    await _openTab(tester, 'Störungen');
    expect(find.text('Funkloch'), findsOneWidget);
    gateway.failure = null;
    await tester.tap(find.text('Nochmals versuchen'));
    await settle(tester);
    expect(find.byType(DisruptionCard), findsOneWidget);
  });

  testWidgets('Tafel: Meldung oben, betroffene Abfahrt öffnet Details', (
    tester,
  ) async {
    await pumpOeviApp(tester);
    await _openTab(tester, 'Suchen');
    await tester.enterText(find.byType(TextField), 'Zytglogge');
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    await tester.tap(find.widgetWithText(ListTile, 'Bern, Zytglogge'));
    await settle(tester);
    expect(find.byType(DepartureBoardScreen), findsOneWidget);
    expect(find.byType(DisruptionCard), findsOneWidget);

    final affected = find.byWidgetPredicate(
      (w) => w is DepartureTile && w.onDisruptionTap != null,
    );
    expect(affected, findsWidgets);
    final plain = find.byWidgetPredicate(
      (w) => w is DepartureTile && w.onDisruptionTap == null,
    );
    expect(plain, findsWidgets);
    await tester.tap(affected.first);
    await settle(tester);
    expect(find.byType(DisruptionDetail), findsOneWidget);
    Navigator.of(tester.element(find.byType(DisruptionDetail))).pop();
    await settle(tester);
    await tester.tap(find.byType(DisruptionCard));
    await settle(tester);
    expect(find.byType(DisruptionDetail), findsOneWidget);
  });

  testWidgets('Heute: Hinweis auf der Favoriten-Karte', (tester) async {
    await pumpOeviApp(tester, prefs: _favorites(['Bern, Zytglogge']));
    final hint = find.textContaining('Umzugs');
    expect(hint, findsOneWidget);
    await tester.tap(hint);
    await settle(tester);
    expect(find.byType(DisruptionDetail), findsOneWidget);
  });

  testWidgets('auf Französisch', (tester) async {
    await pumpOeviApp(
      tester,
      locale: const Locale('fr'),
      prefs: {
        ..._favorites(['Bern, Zytglogge', 'Zürich HB']),
        'settings.language': 'fr',
      },
      overrides: [
        transitGatewayProvider.overrideWithValue(
          DemoTransitGateway(
            clock: () => fixedNow,
            latency: Duration.zero,
            language: 'fr',
          ),
        ),
      ],
    );
    await _openTab(tester, 'Perturbations');
    expect(find.text('En cours · jusqu’à aujourd’hui 22:00'), findsOneWidget);
    expect(find.textContaining('cortège'), findsOneWidget);
    expect(find.textContaining('Prévu dès'), findsOneWidget);
  });

  testWidgets('Statustexte: offen, morgen, später, vorbei', (tester) async {
    await pumpOeviApp(tester);
    final context = tester.element(find.byType(Scaffold).first);
    final now = fixedNow;
    final utc = now.toUtc();
    String status(Disruption d) => disruptionStatus(context, d, now);
    expect(status(const Disruption(id: 'a', title: 'T')), 'Gilt jetzt');
    expect(
      status(
        Disruption(
          id: 'b',
          title: 'T',
          validity: [(start: utc.add(const Duration(days: 1)), end: null)],
        ),
      ),
      'Geplant ab morgen ${formatClock(context, now)}',
    );
    expect(
      status(
        Disruption(
          id: 'c',
          title: 'T',
          validity: [(start: utc.subtract(const Duration(days: 2)), end: utc)],
        ),
      ),
      'Gilt jetzt',
    );
  });
}
