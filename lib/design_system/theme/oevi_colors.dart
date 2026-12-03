import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';

/// Övi-spezifische Farben, die Material 3 nicht abdeckt.
///
/// Zugriff im Widget-Baum über `context.oeviColors`.
@immutable
class OeviColors extends ThemeExtension<OeviColors> {
  const OeviColors({
    required this.status,
    required this.neutral,
    required this.accent,
  });

  /// Status-Farben (pünktlich, verspätet, Ausfall, Info).
  final OeviStatusColors status;

  /// Neutrale Flächen- und Textfarben.
  final OeviNeutralColors neutral;

  /// Gewählter Akzent (u. a. für die Maskottchen-Farben).
  final OeviAccent accent;

  @override
  OeviColors copyWith({
    OeviStatusColors? status,
    OeviNeutralColors? neutral,
    OeviAccent? accent,
  }) => OeviColors(
    status: status ?? this.status,
    neutral: neutral ?? this.neutral,
    accent: accent ?? this.accent,
  );

  /// Farbsätze werden nicht interpoliert, sondern bei der Hälfte umgeschaltet.
  /// Der weiche Übergang entsteht über `AnimatedTheme` auf Material-Ebene.
  @override
  OeviColors lerp(covariant OeviColors? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}

/// Bequemer Zugriff auf [OeviColors].
extension OeviColorsContext on BuildContext {
  OeviColors get oeviColors => Theme.of(this).extension<OeviColors>()!;
}
