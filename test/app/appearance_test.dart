import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/oevi_world/application/scene_provider.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/features/settings/domain/app_settings.dart';
import 'package:oevi/features/settings/presentation/appearance_screen.dart';

import '../helpers/pump_app.dart';

Future<void> openAppearance(WidgetTester tester) async {
  await tester.tap(find.text('Mehr'));
  await settle(tester);
  await tester.tap(find.text('Darstellung'));
  await settle(tester);
  expect(find.byType(AppearanceScreen), findsOneWidget);
}

void main() {
  testWidgets('Akzentfarbe ändert Theme und wird gespeichert', (tester) async {
    final container = await pumpOeviApp(tester);
    await openAppearance(tester);

    final swatch = find.byWidgetPredicate(
      (w) => w is AccentSwatch && w.accent == OeviAccent.alpenglow,
    );
    await tester.ensureVisible(swatch);
    await tester.pumpAndSettle();
    await tester.tap(swatch);
    await settle(tester);

    expect(
      container.read(settingsControllerProvider).accent,
      OeviAccent.alpenglow,
    );
    final selected = tester.widget<AccentSwatch>(swatch);
    expect(selected.selected, isTrue);
    final theme = Theme.of(tester.element(find.byType(AppearanceScreen)));
    expect(
      theme.colorScheme.primary,
      isNot(
        Theme.of(tester.element(find.byType(AppearanceScreen)))
            .colorScheme
            .surface,
      ),
    );
  });

  testWidgets('Dunkelmodus lässt sich wählen', (tester) async {
    final container = await pumpOeviApp(tester);
    await openAppearance(tester);

    await tester.tap(find.text('Dunkel'));
    await settle(tester);

    expect(
      container.read(settingsControllerProvider).themeMode,
      AppThemeMode.dark,
    );
    expect(
      Theme.of(tester.element(find.byType(AppearanceScreen))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('Sprache wechselt die Oberfläche sofort', (tester) async {
    final container = await pumpOeviApp(tester);
    await openAppearance(tester);

    final italiano = find.text('Italiano');
    await tester.ensureVisible(italiano);
    await tester.pumpAndSettle();
    await tester.tap(italiano);
    await settle(tester);

    expect(container.read(settingsControllerProvider).languageCode, 'it');
    expect(find.text('Lingua'), findsOneWidget);

    await tester.tap(find.byType(ChoiceChip).first);
    await settle(tester);
    expect(container.read(settingsControllerProvider).languageCode, isNull);
  });

  testWidgets('gespeicherte Einstellungen werden beim Start angewendet', (
    tester,
  ) async {
    await pumpOeviApp(
      tester,
      prefs: {'settings.themeMode': 'dark', 'settings.language': 'en'},
    );
    expect(find.text('Today'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Today'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('Wetter-Vorschau ändert die Övi-Welt', (tester) async {
    final container = await pumpOeviApp(tester);
    await openAppearance(tester);

    final rain = find.widgetWithText(ChoiceChip, 'Regen');
    await tester.scrollUntilVisible(
      rain,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(rain);
    await settle(tester);
    expect(container.read(weatherPreviewProvider), WeatherCondition.rain);
    expect(container.read(sceneProvider).weather, WeatherCondition.rain);
    expect(tester.widget<ChoiceChip>(rain).selected, isTrue);

    final auto = find.widgetWithText(ChoiceChip, 'Automatisch');
    await tester.tap(auto);
    await settle(tester);
    expect(container.read(weatherPreviewProvider), isNull);
  });
}
