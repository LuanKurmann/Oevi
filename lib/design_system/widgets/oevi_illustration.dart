import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Eine SVG-Illustration mit Screenreader-Beschreibung.
///
/// Ist [semanticLabel] `null`, gilt die Illustration als dekorativ und wird
/// vom Screenreader übersprungen.
class OeviIllustration extends StatelessWidget {
  const new(
    this.asset, {
    super.key,
    this.semanticLabel,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  final String asset;
  final String? semanticLabel;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final picture = SvgPicture.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      excludeFromSemantics: true,
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: picture);
    return Semantics(label: label, image: true, child: picture);
  }
}
