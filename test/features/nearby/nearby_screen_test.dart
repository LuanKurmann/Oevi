import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure_repository.dart';
import 'package:oevi/features/departures/presentation/departure_board_screen.dart';
import 'package:oevi/features/nearby/application/nearby_controller.dart';
import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/nearby/presentation/nearby_entry.dart';
import 'package:oevi/features/nearby/presentation/nearby_screen.dart';
import 'package:oevi/features/nearby/presentation/radar_view.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';
import 'package:oevi/features/transit/domain/transit_gateway.dart';

import 'package:oevi/l10n/generated/app_localizations.dart';

import '../../helpers/fake_location.dart';
import '../../helpers/pump_app.dart';

/// Demo-Fahrplan, dessen Umkreissuche wahlweise scheitert oder leer ist.
class _Gateway implements TransitGateway {
  new({this.failure, this.empty = false});
  final Failure? failure;
  final bool empty;
  final _demo = DemoTransitGateway(
    clock: () => fixedNow,
    latency: Duration.zero,
  );

  @override
  Future<Result<List<Stop>>> stopsNear(
    GeoPoint position, {
    int radiusMeters = 1000,
  }) async {
    if (failure case final f?) return Result.err(f);
    if (empty) return const Result.ok([]);
    return await _demo.stopsNear(position, radiusMeters: radiusMeters);
  }

  @override
  Future<Result<List<Stop>>> searchStops(String query) =>
      _demo.searchStops(query);

  @override
  Future<Result<StopDepartures>> departures(String stopId) =>
      _demo.departures(stopId);
}

void main() {
  late FakeLocationSource location;

  setUp(() => location = FakeLocationSource());

  Future<void> openNearby(
    WidgetTester tester, {
    TransitGateway? gateway,
    bool demo = true,
    Locale locale = const Locale('de'),
  }) async {
    await pumpOeviApp(
      tester,
      locale: locale,
      overrides: [
        locationSourceProvider.overrideWithValue(location),
        transitGatewayProvider.overrideWithValue(
          gateway ??
              DemoTransitGateway(clock: () => fixedNow, latency: Duration.zero),
        ),
        isDemoModeProvider.overrideWithValue(demo),
      ],
    );
    await tester.tap(find.byIcon(Icons.search_rounded).last);
    await settle(tester);
    await tester.tap(find.byType(NearbyEntry));
    await settle(tester);
  }

  testWidgets('Einwilligung, dann Radar und Liste nach Entfernung', (
    tester,
  ) async {
    await openNearby(tester);
    expect(find.byType(NearbyScreen), findsOneWidget);
    expect(find.text('Was fährt hier in der Nähe?'), findsOneWidget);
    expect(find.textContaining('100 m'), findsOneWidget);
    expect(location.positions, 0);

    await tester.tap(find.text('Standort verwenden'));
    await settle(tester);
    expect(location.requests, 1);
    expect(find.byType(RadarView), findsOneWidget);
    expect(find.text('Zürich HB'), findsOneWidget);
    expect(find.text('90 m'), findsOneWidget);
    expect(find.textContaining('Min. zu Fuss'), findsWidgets);
    expect(find.textContaining('Demo-Fahrplan'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await settle(tester);
    expect(location.positions, 2);

    await tester.tap(find.text('Zürich HB'));
    await settle(tester);
    expect(find.byType(DepartureBoardScreen), findsOneWidget);
  });

  testWidgets('Tippen auf einen Radar-Punkt öffnet die Tafel', (tester) async {
    location.status = LocationPermission.granted;
    await openNearby(tester);
    final dot = find.descendant(
      of: find.byType(RadarView),
      matching: find.byType(GestureDetector),
    );
    await tester.tap(dot.first);
    await settle(tester);
    expect(find.byType(DepartureBoardScreen), findsOneWidget);
  });

  testWidgets('ungefährer Standort und Kilometer', (tester) async {
    location
      ..status = LocationPermission.approximate
      ..position = const GeoPoint(46.686, 7.863);
    await openNearby(tester, demo: false);
    expect(find.textContaining('ungefährer Standort'), findsOneWidget);
    expect(find.textContaining('km'), findsWidgets);
    expect(find.textContaining('Demo-Fahrplan'), findsNothing);
  });

  testWidgets('abgelehnt → nochmals fragen', (tester) async {
    location.afterRequest = LocationPermission.denied;
    await openNearby(tester);
    await tester.tap(find.text('Standort verwenden'));
    await settle(tester);
    expect(find.text('Kein Standort, kein Radar'), findsOneWidget);
    location.afterRequest = LocationPermission.granted;
    await tester.tap(find.text('Nochmals fragen'));
    await settle(tester);
    expect(find.text('Zürich HB'), findsOneWidget);
  });

  testWidgets('dauerhaft abgelehnt → Einstellungen, danach prüfen', (
    tester,
  ) async {
    location.status = LocationPermission.deniedForever;
    await openNearby(tester);
    expect(find.textContaining('in den Einstellungen'), findsOneWidget);
    await tester.tap(find.text('Einstellungen öffnen'));
    await settle(tester);
    expect(location.openedSettings, [LocationProblem.permissionDeniedForever]);
    location.status = LocationPermission.granted;
    await tester.tap(find.text('Nochmals versuchen'));
    await settle(tester);
    expect(find.text('Zürich HB'), findsOneWidget);
  });

  testWidgets('Standortdienste aus', (tester) async {
    location
      ..status = LocationPermission.granted
      ..problem = LocationProblem.serviceDisabled;
    await openNearby(tester);
    expect(find.text('Standortdienste sind aus'), findsOneWidget);
    await tester.tap(find.text('Einstellungen öffnen'));
    await settle(tester);
    expect(location.openedSettings, [LocationProblem.serviceDisabled]);
  });

  testWidgets('kein Standort gefunden → nochmals', (tester) async {
    location
      ..status = LocationPermission.granted
      ..problem = LocationProblem.timeout;
    await openNearby(tester);
    expect(find.text('Övi findet dich nicht'), findsOneWidget);
    location.problem = null;
    await tester.tap(find.text('Nochmals versuchen'));
    await settle(tester);
    expect(find.text('Zürich HB'), findsOneWidget);
  });

  testWidgets('keine Haltestelle in 5 km', (tester) async {
    location.status = LocationPermission.granted;
    await openNearby(tester, gateway: _Gateway(empty: true));
    expect(find.text('Weit und breit keine Haltestelle'), findsOneWidget);
    await tester.tap(find.text('Nochmals versuchen'));
    await settle(tester);
    expect(location.positions, 2);
  });

  testWidgets('Fahrplan nicht erreichbar', (tester) async {
    location.status = LocationPermission.granted;
    await openNearby(tester, gateway: _Gateway(failure: Failure.offline));
    expect(find.text('Funkloch'), findsOneWidget);
    await tester.tap(find.text('Nochmals versuchen'));
    await settle(tester);
    expect(location.positions, 2);
  });

  testWidgets('auf Französisch', (tester) async {
    location.status = LocationPermission.granted;
    await openNearby(tester, locale: const Locale('fr'));
    expect(find.text('À proximité'), findsOneWidget);
    expect(find.textContaining('min à pied'), findsWidgets);
  });

  testWidgets('Entfernungen werden lokal formatiert', (tester) async {
    await pumpOeviApp(tester);
    final context = tester.element(find.byType(Scaffold).first);
    final l10n = AppLocalizations.of(context);
    expect(distanceLabel(l10n, 1449), '1,4 km');
    expect(distanceLabel(l10n, 124), '120 m');
  });

  group('Animationen', () {
    testWidgets('Radar mit Wellen und aufploppenden Haltestellen', (
      tester,
    ) async {
      location.status = LocationPermission.granted;
      await openNearby(tester);
      // Bewegung wieder einschalten; anderer Ort → neue Haltestellen ploppen.
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pump();
      location.position = const GeoPoint(46.9489, 7.4392);
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final scale = tester.widget<ScaleTransition>(
        find
            .descendant(
              of: find.byType(RadarView),
              matching: find.byType(ScaleTransition),
            )
            .last,
      );
      expect(scale.scale.value, lessThan(1));
      await tester.pump(RadarView.popDuration);
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Radar-Symbol im Einstieg pulsiert', (tester) async {
      await pumpOeviApp(tester);
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.tap(find.byIcon(Icons.search_rounded).last);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.byType(PulsingRadarIcon), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
