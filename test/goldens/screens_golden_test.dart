@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../app/appearance_test.dart' show openAppearance;
import '../helpers/pump_app.dart';

/// Bildvergleiche der wichtigsten Bildschirme.
///
/// Aktualisieren: `flutter test --tags golden --update-goldens`
void main() {
  Future<void> expectGolden(WidgetTester tester, String name) =>
      expectLater(find.byType(MaterialApp), matchesGoldenFile('$name.png'));

  testWidgets('Heute – hell, Tag', (tester) async {
    await pumpOeviApp(tester);
    await expectGolden(tester, 'today_light_day');
  });

  testWidgets('Heute – dunkel, Nacht', (tester) async {
    await pumpOeviApp(
      tester,
      prefs: {'settings.themeMode': 'dark'},
      now: DateTime(2026, 12, 3, 23),
    );
    await expectGolden(tester, 'today_dark_night');
  });

  testWidgets('Heute – Winter, Akzent Alpenglühen, Französisch', (
    tester,
  ) async {
    await pumpOeviApp(
      tester,
      prefs: {'settings.accent': 'alpenglow', 'settings.language': 'fr'},
      now: DateTime(2026, 1, 20, 9),
    );
    await expectGolden(tester, 'today_winter_alpenglow_fr');
  });

  testWidgets('Darstellung – hell', (tester) async {
    await pumpOeviApp(tester);
    await openAppearance(tester);
    await expectGolden(tester, 'appearance_light');
  });

  testWidgets('Darstellung – dunkel, Lavendel', (tester) async {
    await pumpOeviApp(
      tester,
      prefs: {'settings.themeMode': 'dark', 'settings.accent': 'lavendel'},
    );
    await openAppearance(tester);
    await expectGolden(tester, 'appearance_dark_lavendel');
  });
}
