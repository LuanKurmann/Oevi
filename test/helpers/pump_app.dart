import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/app.dart';
import 'package:oevi/core/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  SharedPreferences.setMockInitialValues(prefs);
  final sharedPrefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      clockProvider.overrideWithValue(() => now ?? fixedNow),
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
