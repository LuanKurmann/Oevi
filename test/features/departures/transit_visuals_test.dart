import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';
import 'package:oevi/l10n/generated/app_localizations_de.dart';

void main() {
  final AppLocalizations l10n = AppLocalizationsDe();

  test('jedes Verkehrsmittel hat Farbe und Namen', () {
    final colors = {for (final m in TransitMode.values) modeColor(m)};
    expect(colors, hasLength(TransitMode.values.length));
    final names = {for (final m in TransitMode.values) modeLabel(l10n, m)};
    expect(names, hasLength(TransitMode.values.length));
    expect(hasPlatforms(TransitMode.train), isTrue);
    expect(hasPlatforms(TransitMode.bus), isFalse);
  });

  test('jeder Fehler hat Text und Bild', () {
    for (final f in Failure.values) {
      final (title, message) = failureTexts(l10n, f);
      expect(title, isNotEmpty);
      expect(message, isNotEmpty);
      expect(failureIllustration(f), endsWith('.svg'));
    }
  });

  testWidgets('Piktogramm für „anderes“ ohne SVG', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: TransitPictogram(TransitMode.other)),
    );
    expect(find.byIcon(Icons.directions_transit_rounded), findsOneWidget);
  });
}
