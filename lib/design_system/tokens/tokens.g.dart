// GENERATED CODE – NICHT VON HAND ÄNDERN.
// Quelle: design/tokens.json · Generator: design/tools/generate_tokens.py
// ignore_for_file: public_member_api_docs, lines_longer_than_80_chars

import 'package:flutter/animation.dart' show Cubic;
import 'package:flutter/painting.dart' show Color;

/// Vom Nutzer wählbare Akzentfarben (Standard: [OeviAccent.fallback]).
enum OeviAccent {
  petrol(
    id: 'petrol',
    seed: Color(0xFF0E7C86),
    mascot: Color(0xFF0E7C86),
    mascotShade: Color(0xFF0A5A61),
    mascotHighlight: Color(0xFF3FA3AB),
    stripe: Color(0xFFFFA374),
    labels: {'de': 'Petrol', 'fr': 'Pétrole', 'it': 'Petrolio', 'en': 'Petrol'},
  ),
  seeblau(
    id: 'seeblau',
    seed: Color(0xFF2F7FD3),
    mascot: Color(0xFF2F7FD3),
    mascotShade: Color(0xFF1F5C9E),
    mascotHighlight: Color(0xFF6AA8E8),
    stripe: Color(0xFFFFD27A),
    labels: {
      'de': 'Seeblau',
      'fr': 'Bleu lac',
      'it': 'Blu lago',
      'en': 'Lake blue',
    },
  ),
  alpenglow(
    id: 'alpenglow',
    seed: Color(0xFFD35A87),
    mascot: Color(0xFFD35A87),
    mascotShade: Color(0xFFA23F66),
    mascotHighlight: Color(0xFFEB8DB0),
    stripe: Color(0xFFFFE29A),
    labels: {
      'de': 'Alpenglühen',
      'fr': 'Alpenglow',
      'it': 'Enrosadira',
      'en': 'Alpenglow',
    },
  ),
  wiese(
    id: 'wiese',
    seed: Color(0xFF3E9B5C),
    mascot: Color(0xFF3E9B5C),
    mascotShade: Color(0xFF2B7243),
    mascotHighlight: Color(0xFF74C28D),
    stripe: Color(0xFFFFA374),
    labels: {'de': 'Wiese', 'fr': 'Prairie', 'it': 'Prato', 'en': 'Meadow'},
  ),
  lavendel(
    id: 'lavendel',
    seed: Color(0xFF7B61C9),
    mascot: Color(0xFF7B61C9),
    mascotShade: Color(0xFF5A449A),
    mascotHighlight: Color(0xFFA792E3),
    stripe: Color(0xFFFFD27A),
    labels: {
      'de': 'Lavendel',
      'fr': 'Lavande',
      'it': 'Lavanda',
      'en': 'Lavender',
    },
  ),
  aprikose(
    id: 'aprikose',
    seed: Color(0xFFE07A3F),
    mascot: Color(0xFFE9844A),
    mascotShade: Color(0xFFB9602D),
    mascotHighlight: Color(0xFFF7B184),
    stripe: Color(0xFF0E7C86),
    labels: {
      'de': 'Aprikose',
      'fr': 'Abricot',
      'it': 'Albicocca',
      'en': 'Apricot',
    },
  );

  const OeviAccent({
    required this.id,
    required this.seed,
    required this.mascot,
    required this.mascotShade,
    required this.mascotHighlight,
    required this.stripe,
    required this.labels,
  });

  /// Stabile ID für die Speicherung (nie umbenennen).
  final String id;

  /// Seed für `ColorScheme.fromSeed`.
  final Color seed;

  /// Körperfarbe des Maskottchens.
  final Color mascot;

  /// Schattenfarbe des Maskottchens.
  final Color mascotShade;

  /// Glanzlicht des Maskottchens.
  final Color mascotHighlight;

  /// Zierstreifen des Maskottchens.
  final Color stripe;

  /// Anzeigenamen pro Sprachcode (de, fr, it, en).
  final Map<String, String> labels;

  /// Standard-Akzent.
  static const OeviAccent fallback = OeviAccent.petrol;

  /// Findet einen Akzent anhand seiner [id], sonst [fallback].
  static OeviAccent fromId(String? id) =>
      values.firstWhere((a) => a.id == id, orElse: () => fallback);

  /// Anzeigename in [languageCode], Rückfall auf Deutsch.
  String label(String languageCode) => labels[languageCode] ?? labels['de']!;
}

/// Neutrale Flächen- und Textfarben.
final class OeviNeutralColors {
  const OeviNeutralColors({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.outline,
    required this.ink,
    required this.inkMuted,
  });

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color outline;
  final Color ink;
  final Color inkMuted;

  static const OeviNeutralColors light = OeviNeutralColors(
    background: Color(0xFFFBF8F3),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFF3EEE6),
    outline: Color(0xFFD9D2C7),
    ink: Color(0xFF1F2A37),
    inkMuted: Color(0xFF5B6675),
  );

  static const OeviNeutralColors dark = OeviNeutralColors(
    background: Color(0xFF141729),
    surface: Color(0xFF1C2036),
    surfaceVariant: Color(0xFF262B47),
    outline: Color(0xFF3A4066),
    ink: Color(0xFFEEF0FA),
    inkMuted: Color(0xFFA9AFCB),
  );
}

/// Status-Farben – unabhängig vom Akzent, immer mit Icon und Text kombinieren.
final class OeviStatusColors {
  const OeviStatusColors({
    required this.onTime,
    required this.delayed,
    required this.delayedContainer,
    required this.cancelled,
    required this.cancelledContainer,
    required this.info,
  });

  final Color onTime;
  final Color delayed;
  final Color delayedContainer;
  final Color cancelled;
  final Color cancelledContainer;
  final Color info;

  static const OeviStatusColors light = OeviStatusColors(
    onTime: Color(0xFF1B7A50),
    delayed: Color(0xFF9A5C00),
    delayedContainer: Color(0xFFFFF1D6),
    cancelled: Color(0xFFBE3241),
    cancelledContainer: Color(0xFFFDE3E6),
    info: Color(0xFF2D6BBA),
  );

  static const OeviStatusColors dark = OeviStatusColors(
    onTime: Color(0xFF5FD39A),
    delayed: Color(0xFFFFC15E),
    delayedContainer: Color(0xFF4A3511),
    cancelled: Color(0xFFFF8A96),
    cancelledContainer: Color(0xFF4D1E25),
    info: Color(0xFF8DB8F2),
  );
}

/// Hintergrundfarben der Verkehrsmittel-Piktogramme (Glyphe weiss).
abstract final class OeviModeColors {
  static const Color train = Color(0xFF4B63CF);
  static const Color sbahn = Color(0xFF3D7CC9);
  static const Color tram = Color(0xFF0E7C86);
  static const Color bus = Color(0xFFC9622A);
  static const Color ship = Color(0xFF1F7FB5);
  static const Color cablecar = Color(0xFFC2477A);
  static const Color funicular = Color(0xFF7656C4);
  static const Color cogwheel = Color(0xFF5E7A2E);
  static const Color metro = Color(0xFF33415C);
}

/// Swiss-Pastell-Illustrationsfarben.
abstract final class OeviPalette {
  static const Color sky = Color(0xFFBFE3F5);
  static const Color skyLight = Color(0xFFEAF6FB);
  static const Color sun = Color(0xFFFFD27A);
  static const Color sunGlow = Color(0xFFFFE9B8);
  static const Color mountain = Color(0xFF9DB4D3);
  static const Color mountainDark = Color(0xFF7D96BD);
  static const Color snow = Color(0xFFFFFFFF);
  static const Color meadow = Color(0xFFA8D8A0);
  static const Color meadowDeep = Color(0xFF7FBF86);
  static const Color lake = Color(0xFF7CC6C9);
  static const Color lakeDeep = Color(0xFF5AAFB4);
  static const Color sand = Color(0xFFF6E7CF);
  static const Color apricot = Color(0xFFFFA374);
  static const Color rose = Color(0xFFF4B6C2);
  static const Color roof = Color(0xFFEE8C6E);
  static const Color roofAlt = Color(0xFFD9776A);
  static const Color rail = Color(0xFF6B7A8F);
  static const Color sleeper = Color(0xFFB79B7A);
  static const Color ink = Color(0xFF1F2A37);
  static const Color cloud = Color(0xFFFFFFFF);
  static const Color nightSky = Color(0xFF1E2348);
  static const Color nightSkyLow = Color(0xFF3A3F7A);
  static const Color nightMountain = Color(0xFF4A4F8C);
  static const Color nightMountainDark = Color(0xFF3A3E73);
  static const Color nightSnow = Color(0xFFC9CFF0);
  static const Color nightMeadow = Color(0xFF2E5E5A);
  static const Color nightMeadowDeep = Color(0xFF244B48);
  static const Color nightLake = Color(0xFF2B4A6B);
  static const Color nightWindow = Color(0xFFFFD27A);
  static const Color nightHouse = Color(0xFF565C96);
  static const Color nightRoof = Color(0xFF7A5A86);
  static const Color nightStar = Color(0xFFFFF6D6);
  static const Color dawnSkyTop = Color(0xFFF7B7A3);
  static const Color dawnSkyBottom = Color(0xFFFFE3C2);
  static const Color duskSkyTop = Color(0xFF7E6BC4);
  static const Color duskSkyBottom = Color(0xFFF59E8B);
  static const Color duskAlpenglow = Color(0xFFF2A1A8);
}

/// Ein Eintrag der Typo-Skala.
final class OeviTypeToken {
  const OeviTypeToken({
    required this.family,
    required this.size,
    required this.weight,
    required this.height,
    this.letterSpacing = 0,
    this.tabularFigures = false,
  });

  final String family;
  final double size;
  final int weight;
  final double height;
  final double letterSpacing;
  final bool tabularFigures;
}

/// Schriften und Typo-Skala.
abstract final class OeviTypography {
  static const String displayFamily = 'Nunito';
  static const String textFamily = 'Inter';

  static const OeviTypeToken displayLarge = OeviTypeToken(
    family: displayFamily,
    size: 40.0,
    weight: 900,
    height: 1.1,
  );
  static const OeviTypeToken headline = OeviTypeToken(
    family: displayFamily,
    size: 28.0,
    weight: 800,
    height: 1.15,
  );
  static const OeviTypeToken title = OeviTypeToken(
    family: displayFamily,
    size: 20.0,
    weight: 800,
    height: 1.2,
  );
  static const OeviTypeToken body = OeviTypeToken(
    family: textFamily,
    size: 16.0,
    weight: 400,
    height: 1.45,
  );
  static const OeviTypeToken bodyStrong = OeviTypeToken(
    family: textFamily,
    size: 16.0,
    weight: 600,
    height: 1.45,
  );
  static const OeviTypeToken label = OeviTypeToken(
    family: textFamily,
    size: 13.0,
    weight: 600,
    height: 1.3,
    letterSpacing: 0.2,
  );
  static const OeviTypeToken departureTime = OeviTypeToken(
    family: textFamily,
    size: 20.0,
    weight: 700,
    height: 1.1,
    tabularFigures: true,
  );
  static const OeviTypeToken countdown = OeviTypeToken(
    family: displayFamily,
    size: 32.0,
    weight: 900,
    height: 1.0,
  );
}

/// Eckenradien.
abstract final class OeviRadius {
  static const double xs = 6.0;
  static const double sm = 10.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double pill = 999.0;
}

/// Abstände (4er-Raster).
abstract final class OeviSpacing {
  static const double xxs = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;
}

/// Bewegung: Dauern und Kurven. Bei reduzierter Bewegung siehe `OeviMotion.of`.
abstract final class OeviMotionTokens {
  static const Duration micro = Duration(milliseconds: 150);
  static const Duration short = Duration(milliseconds: 250);
  static const Duration medium = Duration(milliseconds: 400);
  static const Duration long = Duration(milliseconds: 600);
  static const Duration celebration = Duration(milliseconds: 1500);

  static const Cubic standard = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Cubic emphasized = Cubic(0.3, 0.0, 0.0, 1.0);
  static const Cubic decelerate = Cubic(0.0, 0.0, 0.0, 1.0);
  static const Cubic bounce = Cubic(0.34, 1.56, 0.64, 1.0);
}
