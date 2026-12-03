import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/theme/contrast.dart';
import 'package:oevi/design_system/theme/oevi_colors.dart';
import 'package:oevi/design_system/theme/oevi_theme.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';

void main() {
  group('contrastRatio', () {
    test('Schwarz auf Weiss ergibt 21:1', () {
      expect(
        contrastRatio(const Color(0xFF000000), const Color(0xFFFFFFFF)),
        closeTo(21, 0.01),
      );
    });

    test('gleiche Farben ergeben 1:1', () {
      expect(
        contrastRatio(OeviPalette.sky, OeviPalette.sky),
        closeTo(1, 0.001),
      );
    });

    test('ist symmetrisch', () {
      expect(
        contrastRatio(OeviPalette.ink, OeviPalette.sand),
        closeTo(contrastRatio(OeviPalette.sand, OeviPalette.ink), 1e-9),
      );
    });
  });

  for (final brightness in Brightness.values) {
    final neutral = brightness == Brightness.dark
        ? OeviNeutralColors.dark
        : OeviNeutralColors.light;
    final status = brightness == Brightness.dark
        ? OeviStatusColors.dark
        : OeviStatusColors.light;

    group('Theme ${brightness.name}', () {
      for (final accent in OeviAccent.values) {
        test('${accent.id}: Primär-Text kontrastsicher', () {
          final theme = OeviTheme.build(accent: accent, brightness: brightness);
          final s = theme.colorScheme;
          expect(
            contrastRatio(s.primary, s.onPrimary),
            greaterThanOrEqualTo(kMinTextContrast),
          );
          expect(
            contrastRatio(s.primaryContainer, s.onPrimaryContainer),
            greaterThanOrEqualTo(kMinTextContrast),
          );
          expect(
            contrastRatio(s.primary, neutral.background),
            greaterThanOrEqualTo(kMinGraphicContrast),
            reason: 'Akzent muss sich vom Hintergrund abheben',
          );
        });

        test('${accent.id}: Theme enthält OeviColors mit Akzent', () {
          final theme = OeviTheme.build(accent: accent, brightness: brightness);
          final ext = theme.extension<OeviColors>();
          expect(ext, isNotNull);
          expect(ext!.accent, accent);
          expect(theme.brightness, brightness);
        });
      }

      test('Text-Farben auf allen Flächen ≥ 4.5:1', () {
        for (final bg in [
          neutral.background,
          neutral.surface,
          neutral.surfaceVariant,
        ]) {
          expect(
            contrastRatio(neutral.ink, bg),
            greaterThanOrEqualTo(kMinTextContrast),
          );
          expect(
            contrastRatio(neutral.inkMuted, bg),
            greaterThanOrEqualTo(kMinTextContrast),
          );
        }
      });

      test('Status-Farben als Text auf Flächen ≥ 4.5:1', () {
        for (final bg in [
          neutral.background,
          neutral.surface,
          neutral.surfaceVariant,
        ]) {
          for (final c in [
            status.onTime,
            status.delayed,
            status.cancelled,
            status.info,
          ]) {
            expect(
              contrastRatio(c, bg),
              greaterThanOrEqualTo(kMinTextContrast),
              reason: 'Status $c auf $bg',
            );
          }
        }
        expect(
          contrastRatio(status.delayed, status.delayedContainer),
          greaterThanOrEqualTo(kMinTextContrast),
        );
        expect(
          contrastRatio(status.cancelled, status.cancelledContainer),
          greaterThanOrEqualTo(kMinTextContrast),
        );
      });
    });
  }

  test('Verkehrsmittel-Farben ≥ 3:1 zur weissen Glyphe', () {
    const white = Color(0xFFFFFFFF);
    for (final c in [
      OeviModeColors.train,
      OeviModeColors.sbahn,
      OeviModeColors.tram,
      OeviModeColors.bus,
      OeviModeColors.ship,
      OeviModeColors.cablecar,
      OeviModeColors.funicular,
      OeviModeColors.cogwheel,
      OeviModeColors.metro,
    ]) {
      expect(
        contrastRatio(c, white),
        greaterThanOrEqualTo(kMinGraphicContrast),
        reason: '$c',
      );
    }
  });

  group('OeviAccent', () {
    test('fromId findet bekannte IDs', () {
      for (final a in OeviAccent.values) {
        expect(OeviAccent.fromId(a.id), a);
      }
    });

    test('fromId fällt bei Unbekanntem auf Petrol zurück', () {
      expect(OeviAccent.fromId('gibts-nicht'), OeviAccent.petrol);
      expect(OeviAccent.fromId(null), OeviAccent.fallback);
    });

    test('hat Labels in allen vier Sprachen', () {
      for (final a in OeviAccent.values) {
        for (final lang in ['de', 'fr', 'it', 'en']) {
          expect(a.label(lang), isNotEmpty);
        }
        expect(a.label('xx'), a.labels['de']);
      }
    });

    test('IDs sind eindeutig', () {
      final ids = OeviAccent.values.map((a) => a.id).toSet();
      expect(ids.length, OeviAccent.values.length);
    });
  });

  test('OeviColors.lerp schaltet bei der Hälfte um', () {
    final a = OeviTheme.build(
      accent: OeviAccent.petrol,
      brightness: Brightness.light,
    ).extension<OeviColors>()!;
    final b = OeviTheme.build(
      accent: OeviAccent.wiese,
      brightness: Brightness.dark,
    ).extension<OeviColors>()!;
    expect(a.lerp(b, 0.2).accent, OeviAccent.petrol);
    expect(a.lerp(b, 0.8).accent, OeviAccent.wiese);
    expect(a.lerp(null, 0.8), a);
    expect(a.copyWith(accent: OeviAccent.lavendel).accent, OeviAccent.lavendel);
    expect(a.copyWith().status, a.status);
  });

  test('Text-Stile nutzen die gebündelten Schriften', () {
    final theme = OeviTheme.build(
      accent: OeviAccent.petrol,
      brightness: Brightness.light,
    );
    expect(
      theme.textTheme.headlineMedium!.fontFamily,
      OeviTypography.displayFamily,
    );
    expect(theme.textTheme.bodyLarge!.fontFamily, OeviTypography.textFamily);
    final time = OeviTheme.style(
      OeviTypography.departureTime,
      const Color(0xFF000000),
    );
    expect(time.fontFeatures, contains(const FontFeature.tabularFigures()));
  });
}
