@Tags(['screenshot'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';

import '../app/appearance_test.dart' show openAppearance;
import '../helpers/pump_app.dart';

/// Erzeugt Screenshots in Telefon-Auflösung (1080 × 2400) nach
/// `docs/screenshots/`. Läuft nicht mit den normalen Tests.
///
/// `flutter test --tags screenshot --run-skipped --update-goldens`
void main() {
  const size = Size(360, 800);
  const dpr = 3.0;

  Future<void> shot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../../docs/screenshots/$name.png'),
  );

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await settle(tester);
  }

  testWidgets('01 Heute', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await shot('01_heute');
  });

  testWidgets('02 Heute Nacht dunkel', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      prefs: {'settings.themeMode': 'dark'},
      now: DateTime(2026, 12, 3, 23),
    );
    await shot('02_heute_nacht_dunkel');
  });

  testWidgets('03 Heute Winter', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      prefs: {'settings.accent': 'alpenglow'},
      now: DateTime(2026, 1, 20, 9),
    );
    await shot('03_heute_winter');
  });

  testWidgets('04 Suchen', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openTab(tester, 'Suchen');
    await shot('04_suchen');
  });

  testWidgets('05 Störungen', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openTab(tester, 'Störungen');
    await shot('05_stoerungen');
  });

  testWidgets('06 Mehr', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openTab(tester, 'Mehr');
    await shot('06_mehr');
  });

  testWidgets('07 Darstellung', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openAppearance(tester);
    await shot('07_darstellung');
  });

  testWidgets('08 Darstellung dunkel', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      prefs: {'settings.themeMode': 'dark', 'settings.accent': 'lavendel'},
    );
    await openAppearance(tester);
    await shot('08_darstellung_dunkel');
  });

  testWidgets('09 Wetter-Vorschau, dann Heute bei Gewitter', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openAppearance(tester);
    final storm = find.widgetWithText(ChoiceChip, 'Gewitter');
    await tester.scrollUntilVisible(
      storm,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(storm);
    await settle(tester);
    await shot('09_wetter_vorschau');

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await openTab(tester, 'Heute');
    await shot('10_heute_gewitter');
  });

  testWidgets('11 Heute mit Favoriten', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      now: DateTime(2026, 12, 3, 7, 42),
      prefs: favoritePrefs([
        Favorite(
          stop: demoStop('Bern, Zytglogge'),
          label: 'Zuhause',
          emoji: '🏠',
        ),
        Favorite(stop: demoStop('Zürich HB'), label: 'Büro', emoji: '💼'),
        Favorite(stop: demoStop('Luzern, Bahnhofquai')),
      ]),
    );
    await shot('11_heute_favoriten');
  });

  testWidgets('12 Suche mit Treffern', (tester) async {
    await pumpOeviApp(tester, size: size, devicePixelRatio: dpr);
    await openTab(tester, 'Suchen');
    await tester.enterText(find.byType(TextField), 'zür');
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    await shot('12_suche');
  });

  testWidgets('13 Abfahrtstafel', (tester) async {
    await pumpOeviApp(
      tester,
      size: size,
      devicePixelRatio: dpr,
      now: DateTime(2026, 12, 3, 7, 42),
    );
    await openTab(tester, 'Suchen');
    await tester.enterText(find.byType(TextField), 'Zürich HB');
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    await tester.tap(find.widgetWithText(ListTile, 'Zürich HB'));
    await settle(tester);
    await shot('13_abfahrtstafel');
  });
}
