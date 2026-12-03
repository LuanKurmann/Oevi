import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';
import 'appearance_test.dart' show openAppearance;

/// Automatische Prüfungen nach Flutter-Richtlinien (WCAG 2.2 AA als Ziel).
void main() {
  Future<void> expectGuidelines(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  testWidgets('Heute erfüllt die Richtlinien', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpOeviApp(tester);
    await expectGuidelines(tester);
    handle.dispose();
  });

  testWidgets('Heute erfüllt die Richtlinien im Dunkelmodus', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpOeviApp(tester, prefs: {'settings.themeMode': 'dark'});
    await expectGuidelines(tester);
    handle.dispose();
  });

  testWidgets('Darstellung erfüllt die Richtlinien', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpOeviApp(tester);
    await openAppearance(tester);
    await expectGuidelines(tester);
    handle.dispose();
  });

  for (final scale in [1.5, 2.0]) {
    testWidgets('kein Überlauf bei Textgrösse ${scale * 100}%', (tester) async {
      await pumpOeviApp(tester, textScale: scale, size: const Size(360, 740));
      expect(tester.takeException(), isNull);
      await openAppearance(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
