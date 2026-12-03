import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/features/disruptions/presentation/disruptions_screen.dart';
import 'package:oevi/features/more/presentation/about_screen.dart';
import 'package:oevi/features/more/presentation/more_screen.dart';
import 'package:oevi/features/more/presentation/privacy_screen.dart';
import 'package:oevi/features/search/presentation/search_screen.dart';
import 'package:oevi/features/today/presentation/today_screen.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('startet auf „Heute“ mit Begrüssung und Leerzustand', (
    tester,
  ) async {
    await pumpOeviApp(tester);
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(find.textContaining('Hoi zäme'), findsOneWidget);
    expect(find.text('Noch keine Favoriten'), findsOneWidget);
  });

  testWidgets('Tab-Leiste wechselt zwischen den Bereichen', (tester) async {
    await pumpOeviApp(tester);

    await tester.tap(find.text('Suchen'));
    await settle(tester);
    expect(find.byType(SearchScreen), findsOneWidget);

    await tester.tap(find.text('Störungen'));
    await settle(tester);
    expect(find.byType(DisruptionsScreen), findsOneWidget);

    await tester.tap(find.text('Mehr'));
    await settle(tester);
    expect(find.byType(MoreScreen), findsOneWidget);

    await tester.tap(find.text('Heute'));
    await settle(tester);
    expect(find.byType(TodayScreen), findsOneWidget);
  });

  testWidgets('Leerzustand führt zur Suche', (tester) async {
    await pumpOeviApp(tester);
    await tester.tap(find.text('Haltestelle suchen'));
    await settle(tester);
    expect(find.byType(SearchScreen), findsOneWidget);
  });

  testWidgets('„Mehr“ öffnet Datenschutz und Über Övi', (tester) async {
    await pumpOeviApp(tester);
    await tester.tap(find.text('Mehr'));
    await settle(tester);

    await tester.tap(find.text('Datenschutz'));
    await settle(tester);
    expect(find.byType(PrivacyScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.tap(find.text('Über Övi'));
    await settle(tester);
    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.text('Version 0.1.0'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.description_rounded));
    await settle(tester);
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('nachts schläft Övi und es heisst „Gute Nacht“', (tester) async {
    await pumpOeviApp(tester, now: DateTime(2026, 12, 24, 23));
    expect(find.textContaining('Gute Nacht'), findsOneWidget);
  });

  for (final (locale, title) in [
    (const Locale('fr'), "Aujourd'hui"),
    (const Locale('it'), 'Oggi'),
    (const Locale('en'), 'Today'),
  ]) {
    testWidgets('Systemsprache ${locale.languageCode}', (tester) async {
      await pumpOeviApp(tester, locale: locale);
      expect(find.text(title), findsOneWidget);
    });
  }
}
