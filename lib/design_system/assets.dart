import 'package:oevi/design_system/tokens/tokens.g.dart';

/// Pfade zu den generierten SVG-Illustrationen (`design/assets/`).
abstract final class OeviAssets {
  static const _base = 'design/assets';

  static String scene(String name) => '$_base/scenes/$name.svg';

  /// Szene ohne Övi (Övi wird in der App als eigene Ebene animiert).
  static String sceneBackground(String name) => '$_base/scenes/${name}_bg.svg';

  /// Övi in Seitenansicht in der gewählten Akzentfarbe.
  static String mascotSide(String mood, OeviAccent accent) =>
      '$_base/mascot/side/oevi_side_${mood}_${accent.id}.svg';

  static String mascot(String mood) => '$_base/mascot/oevi_$mood.svg';

  static String mascotForAccent(OeviAccent accent) =>
      '$_base/mascot/accents/oevi_happy_${accent.id}.svg';

  static String pictogram(String mode) => '$_base/pictograms/$mode.svg';

  static const noFavorites = '$_base/empty_states/no_favorites.svg';
  static const noDisruptions = '$_base/empty_states/no_disruptions.svg';
  static const offline = '$_base/empty_states/offline.svg';
}
