import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/theme/oevi_colors.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';

/// Baut das Material-3-Theme von Övi aus den Design-Tokens.
///
/// Die UI-Farben entstehen per [ColorScheme.fromSeed] aus dem gewählten
/// Akzent. Die Material-Tonal-Palette sorgt dafür, dass jeder Akzent in
/// hell und dunkel kontrastsicher ist.
abstract final class OeviTheme {
  /// Theme für [accent] in [brightness].
  static ThemeData build({
    required OeviAccent accent,
    required Brightness brightness,
  }) {
    final dark = brightness == Brightness.dark;
    final neutral = dark ? OeviNeutralColors.dark : OeviNeutralColors.light;
    final status = dark ? OeviStatusColors.dark : OeviStatusColors.light;

    final scheme = ColorScheme.fromSeed(
      seedColor: accent.seed,
      brightness: brightness,
    ).copyWith(error: status.cancelled);

    final textTheme = _textTheme(neutral.ink, neutral.inkMuted);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: neutral.background,
      fontFamily: OeviTypography.textFamily,
      textTheme: textTheme,
      extensions: [
        OeviColors(status: status, neutral: neutral, accent: accent),
      ],
      cardTheme: CardThemeData(
        color: neutral.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OeviRadius.lg),
          side: BorderSide(color: neutral.outline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          minimumSize: const Size(64, 48),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: neutral.outline),
        labelStyle: textTheme.labelLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: neutral.surface,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: neutral.background,
        foregroundColor: neutral.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OeviRadius.md),
        ),
      ),
      dividerTheme: DividerThemeData(color: neutral.outline, space: 1),
    );
  }

  static TextStyle style(OeviTypeToken t, Color color) => TextStyle(
    fontFamily: t.family,
    fontSize: t.size,
    fontWeight: FontWeight.values.firstWhere(
      (w) => w.value == t.weight,
      orElse: () => FontWeight.w400,
    ),
    height: t.height,
    letterSpacing: t.letterSpacing,
    color: color,
    fontFeatures: t.tabularFigures
        ? const [FontFeature.tabularFigures()]
        : null,
  );

  static TextTheme _textTheme(Color ink, Color muted) => TextTheme(
    displayLarge: style(OeviTypography.displayLarge, ink),
    headlineMedium: style(OeviTypography.headline, ink),
    titleLarge: style(OeviTypography.title, ink),
    titleMedium: style(OeviTypography.bodyStrong, ink),
    bodyLarge: style(OeviTypography.body, ink),
    bodyMedium: style(OeviTypography.body, ink),
    bodySmall: style(OeviTypography.label, muted),
    labelLarge: style(OeviTypography.label, ink),
    labelMedium: style(OeviTypography.label, ink),
  );
}
