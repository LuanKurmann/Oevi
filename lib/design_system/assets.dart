import 'package:oevi/design_system/tokens/tokens.g.dart';

/// Pfade zu den generierten SVG-Illustrationen (`design/assets/`).
abstract final class OeviAssets {
  static const _base = 'design/assets';

  static String scene(String name) => '$_base/scenes/$name.svg';

  /// Nur die Landschaft der Szene (transparenter Himmel, ohne Wetter und
  /// Övi) – die App animiert die übrigen Ebenen.
  static String sceneLand(String name) => '$_base/scenes/${name}_land.svg';

  /// Övi in Seitenansicht (Wagenkasten ohne Räder) in der Akzentfarbe.
  static String mascotSide(String mood, OeviAccent accent) =>
      '$_base/mascot/side/oevi_side_${mood}_${accent.id}.svg';

  static String mascot(String mood) => '$_base/mascot/oevi_$mood.svg';

  static String mascotForAccent(OeviAccent accent) =>
      '$_base/mascot/accents/oevi_happy_${accent.id}.svg';

  static String pictogram(String mode) => '$_base/pictograms/$mode.svg';

  static const noFavorites = '$_base/empty_states/no_favorites.svg';
  static const noDisruptions = '$_base/empty_states/no_disruptions.svg';
  static const offline = '$_base/empty_states/offline.svg';

  /// Illustration zu einer Störungsursache (`construction`, `weather`, …).
  static String disruption(String cause) => '$_base/disruptions/$cause.svg';
}
