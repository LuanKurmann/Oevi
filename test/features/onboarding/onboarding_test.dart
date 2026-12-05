import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/app/router.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/onboarding/application/onboarding_controller.dart';
import 'package:oevi/features/onboarding/presentation/onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_app.dart';

void main() {
  String path(ProviderContainer c) =>
      c.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

  const fresh = {OnboardingController.key: false};

  testWidgets('drei Schritte, dann „Heute“', (tester) async {
    final c = await pumpOeviApp(tester, prefs: fresh);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Hoi, ich bin Övi!'), findsOneWidget);
    expect(find.bySemanticsLabel('Schritt 1 von 3'), findsOneWidget);

    await tester.tap(find.text('Weiter'));
    await settle(tester);
    expect(find.text('Wo steigst du ein?'), findsOneWidget);
    await tester.tap(find.text('Weiter'));
    await settle(tester);
    expect(find.text('Övi passt auf dich auf'), findsOneWidget);
    expect(find.bySemanticsLabel('Schritt 3 von 3'), findsOneWidget);

    await tester.tap(find.text('Los geht’s'));
    await settle(tester);
    expect(path(c), Routes.today);
    expect(c.read(onboardingDoneProvider), isTrue);
    expect(
      c.read(sharedPreferencesProvider).getBool(OnboardingController.key),
      isTrue,
    );
  });

  testWidgets('überspringen und mit Animationen wischen', (tester) async {
    final c = await pumpOeviApp(tester, prefs: fresh);
    // Mit Animation blättern (Övi schwebt endlos, daher feste Zeit).
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pump();
    await tester.tap(find.text('Weiter'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Wo steigst du ein?'), findsOneWidget);
    disableAnimations(tester);
    await tester.pump();
    await tester.tap(find.text('Überspringen'));
    await settle(tester);
    expect(path(c), Routes.today);
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('aus Schritt 2 direkt zur Suche bzw. in die Nähe', (
    tester,
  ) async {
    final c = await pumpOeviApp(tester, prefs: fresh);
    await tester.tap(find.text('Weiter'));
    await settle(tester);
    await tester.tap(find.text('Haltestelle suchen'));
    await settle(tester);
    expect(path(c), Routes.search);
  });

  testWidgets('In der Nähe', (tester) async {
    final c = await pumpOeviApp(tester, prefs: fresh);
    await tester.tap(find.text('Weiter'));
    await settle(tester);
    await tester.tap(find.text('In der Nähe'));
    // Die Ortung sucht noch (Fortschrittsbalken): feste Zeit statt warten.
    await tester.pump(const Duration(seconds: 1));
    expect(path(c), Routes.nearby);
  });

  group('wer schon Övi nutzt, sieht es nicht', () {
    Future<ProviderContainer> container(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('neue Installation: zeigen', () async {
      expect((await container({})).read(onboardingDoneProvider), isFalse);
    });

    test('mit Favoriten: nicht zeigen', () async {
      final c = await container(
        favoritePrefs([Favorite(stop: demoStop('Basel SBB'))]),
      );
      expect(c.read(onboardingDoneProvider), isTrue);
    });

    test('mit Routinen: nicht zeigen', () async {
      final c = await container({
        'routines.v1':
            '[{"id":"r","stop":{"id":"x","name":"X"},"start":1,"end":2}]',
      });
      expect(c.read(onboardingDoneProvider), isTrue);
    });
  });
}
