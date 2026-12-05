import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/app.dart';
import 'package:oevi/core/links/legal_links.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/journeys/application/journey_providers.dart';
import 'package:oevi/features/journeys/data/demo_journey_planner.dart';
import 'package:oevi/features/onboarding/application/onboarding_controller.dart';
import 'package:oevi/features/routines/application/routine_providers.dart';
import 'package:oevi/features/routines/domain/routine_ports.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:oevi/features/weather/application/weather_providers.dart';
import 'package:oevi/features/weather/domain/weather_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_routines.dart';
import 'fake_weather.dart';

/// Fester Zeitpunkt für Tests: Sommer, mitten am Tag.
final fixedNow = DateTime(2026, 7, 14, 10, 30);

/// Schaltet Animationen ab (wie „Bewegung reduzieren“), damit
/// `pumpAndSettle` nicht an Endlos-Animationen hängen bleibt.
void disableAnimations(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// Startet die ganze App mit leeren (oder vorgegebenen) Einstellungen.
Future<ProviderContainer> pumpOeviApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  DateTime? now,
  Locale locale = const Locale('de'),
  Size size = const Size(390, 844),
  double textScale = 1,
  double? devicePixelRatio,
  List<Override> overrides = const [],
  LinkOpener? openLink,
  WeatherSource? weather,
  RoutineNotifications? notifications,
  RoutineScheduler? scheduler,
}) async {
  disableAnimations(tester);
  if (devicePixelRatio != null) tester.view.devicePixelRatio = devicePixelRatio;
  tester.view
    ..physicalSize = size * tester.view.devicePixelRatio
    ..platformDispatcher.localesTestValue = [locale]
    ..platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  // Onboarding nur in Tests, die es ausdrücklich wollen.
  SharedPreferences.setMockInitialValues({
    OnboardingController.key: true,
    ...prefs,
  });
  final sharedPrefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      clockProvider.overrideWithValue(() => now ?? fixedNow),
      // Tests fragen nie das echte Wetter ab.
      weatherSourceProvider.overrideWithValue(weather ?? FakeWeatherSource()),
      // Keine echten Benachrichtigungen und keine Hintergrundplanung.
      routineNotificationsProvider.overrideWithValue(
        notifications ?? FakeRoutineNotifications(),
      ),
      routineSchedulerProvider.overrideWithValue(
        scheduler ?? FakeRoutineScheduler(),
      ),
      // Nie einen echten Browser öffnen.
      linkOpenerProvider.overrideWithValue(openLink ?? (_) async => true),
      // Demo-Fahrplan ohne künstliche Wartezeit (ausser der Test setzt
      // einen eigenen Fahrplan).
      if (overrides.isEmpty)
        journeyPlannerProvider.overrideWithValue(
          DemoJourneyPlanner(
            clock: () => now ?? fixedNow,
            latency: Duration.zero,
          ),
        ),
      if (overrides.isEmpty)
        transitGatewayProvider.overrideWithValue(
          DemoTransitGateway(
            clock: () => now ?? fixedNow,
            latency: Duration.zero,
          ),
        ),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const OeviApp()),
  );
  await settle(tester);
  return container;
}

/// Wartet, bis SVGs geladen und Übergänge fertig sind.
Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}

/// Gespeicherte Favoriten für [pumpOeviApp] (`prefs`).
Map<String, Object> favoritePrefs(List<Favorite> favorites) => {
  SharedPrefsFavoritesRepository.key: jsonEncode([
    for (final f in favorites) f.toJson(),
  ]),
};

/// Demo-Haltestelle nach Name.
Stop demoStop(String name) =>
    DemoTransitGateway.stops.firstWhere((s) => s.name == name);
