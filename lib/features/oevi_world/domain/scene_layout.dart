import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:oevi/features/oevi_world/domain/scene.dart';

/// Ein Punkt in Szenen-Einheiten (Szene 390 × 220). Bewusst ohne
/// `dart:ui`, damit die Logik reines Dart bleibt.
typedef ScenePoint = ({double x, double y});

/// Welche bewegten Elemente eine Szene zeigt.
@immutable
final class SceneEffects {
  const new({
    required this.sun,
    required this.moon,
    required this.stars,
    required this.clouds,
    required this.birds,
    required this.snow,
    required this.leaves,
    required this.smoke,
  });

  /// Leitet die Effekte aus Tageszeit und Jahreszeit ab.
  factory forScene(SceneState scene) {
    final night = scene.phase == DayPhase.night;
    final winter = scene.season == Season.winter;
    final autumn = scene.season == Season.autumn;
    return SceneEffects(
      sun: !night,
      moon: night,
      stars: night,
      clouds: !night,
      birds: !night && !winter,
      snow: winter,
      leaves: autumn,
      smoke: winter || autumn || night,
    );
  }

  final bool sun;
  final bool moon;
  final bool stars;
  final bool clouds;
  final bool birds;
  final bool snow;
  final bool leaves;
  final bool smoke;
}

/// Ein Stern: Lage, Grösse und eigener Funkel-Rhythmus.
@immutable
final class Star {
  const new({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.period,
  });

  final double x;
  final double y;
  final double radius;
  final double phase;
  final double period;

  /// Deckkraft 0,35…1 zum Zeitpunkt [t].
  double opacityAt(double t) =>
      0.675 + 0.325 * math.sin(2 * math.pi * (t / period) + phase);
}

/// Eine Wolke, die langsam nach rechts zieht und links wieder auftaucht.
@immutable
final class Cloud {
  const new({
    required this.startX,
    required this.y,
    required this.scale,
    required this.speed,
    required this.opacity,
  });

  final double startX;
  final double y;
  final double scale;
  final double speed;
  final double opacity;

  /// Breite einer Wolke bei Massstab 1.
  static const double baseWidth = 62;

  /// Linke Kante zum Zeitpunkt [t] (läuft von −margin bis Szenenbreite).
  double xAt(double t) {
    const margin = 90.0;
    const track = SceneLayout.width + margin * 2;
    return (startX + margin + speed * t) % track - margin;
  }
}

/// Ein Teilchen, das von oben nach unten fällt und seitlich pendelt
/// (Schneeflocke oder Blatt).
@immutable
final class FallingParticle {
  const new({
    required this.x,
    required this.y,
    required this.size,
    required this.fallSpeed,
    required this.drift,
    required this.swayAmplitude,
    required this.swayPeriod,
    required this.phase,
    required this.spin,
  });

  final double x;
  final double y;
  final double size;
  final double fallSpeed;
  final double drift;
  final double swayAmplitude;
  final double swayPeriod;
  final double phase;

  /// Drehgeschwindigkeit (rad/s), für Blätter.
  final double spin;

  /// Lage zum Zeitpunkt [t]; verlässt ein Teilchen die Szene, kommt es
  /// am gegenüberliegenden Rand wieder herein.
  ScenePoint positionAt(double t) {
    const pad = 8.0;
    final sway = swayAmplitude * math.sin(2 * math.pi * t / swayPeriod + phase);
    final px =
        (x + drift * t + sway + pad) % (SceneLayout.width + pad * 2) - pad;
    final py = (y + fallSpeed * t + pad) % (SceneLayout.height + pad * 2) - pad;
    return (x: px, y: py);
  }

  /// Drehwinkel zum Zeitpunkt [t].
  double angleAt(double t) => phase + spin * t;
}

/// Ein Rauchwölkchen aus einem Kamin.
typedef SmokePuff = ({double x, double y, double radius, double opacity});

/// Ein Vogel im Flug.
typedef Bird = ({double x, double y, double wing});

/// Feste Lage aller Szenen-Elemente und deterministisch erzeugte Teilchen.
abstract final class SceneLayout {
  static const double width = 390;
  static const double height = 220;

  /// Sonne je Tageszeit (geht morgens links hinter den Bergen auf).
  static ScenePoint sunFor(DayPhase phase) => switch (phase) {
    DayPhase.dawn => (x: 70, y: 92),
    DayPhase.dusk => (x: 300, y: 96),
    DayPhase.day || DayPhase.night => (x: 322, y: 52),
  };

  static const ScenePoint moon = (x: 322, y: 52);

  /// Kamin-Öffnungen. Muss mit `CHIMNEYS` in
  /// design/tools/generate_svgs.py übereinstimmen.
  static const List<ScenePoint> chimneys = [(x: 309, y: 127), (x: 371, y: 132)];

  /// Glitzer-Striche auf dem See (y-Bereich des Sees: 178–190).
  static const List<ScenePoint> lakeGlints = [
    (x: 40, y: 182),
    (x: 150, y: 180),
    (x: 230, y: 185),
    (x: 300, y: 182),
  ];

  static final List<Star> stars = _stars();
  static final List<Cloud> clouds = _clouds();
  static final List<FallingParticle> snowflakes = _snow();
  static final List<FallingParticle> leaves = _leaves();

  static List<Star> _stars() {
    final rnd = math.Random(42);
    return List.generate(
      60,
      (_) => Star(
        x: 4 + rnd.nextDouble() * 382,
        y: 4 + rnd.nextDouble() * 116,
        radius: const [0.8, 1.1, 1.5][rnd.nextInt(3)],
        phase: rnd.nextDouble() * 2 * math.pi,
        period: 1.6 + rnd.nextDouble() * 2.8,
      ),
    );
  }

  static List<Cloud> _clouds() => const [
    Cloud(startX: 40, y: 38, scale: 1, speed: 4.5, opacity: 1),
    Cloud(startX: 176, y: 22, scale: 0.78, speed: 3, opacity: 0.85),
    Cloud(startX: 300, y: 70, scale: 0.6, speed: 6, opacity: 0.7),
  ];

  static List<FallingParticle> _snow() {
    final rnd = math.Random(7);
    return List.generate(90, (i) {
      // Drei Tiefen: kleine, langsame Flocken hinten, grosse vorne.
      final depth = i % 3;
      return FallingParticle(
        x: rnd.nextDouble() * width,
        y: rnd.nextDouble() * height,
        size: const [1.1, 1.7, 2.5][depth] + rnd.nextDouble() * 0.5,
        fallSpeed: const [9.0, 14.0, 22.0][depth] + rnd.nextDouble() * 4,
        drift: 2 + rnd.nextDouble() * 3,
        swayAmplitude: 2 + rnd.nextDouble() * 5,
        swayPeriod: 2.5 + rnd.nextDouble() * 3,
        phase: rnd.nextDouble() * 2 * math.pi,
        spin: 0,
      );
    });
  }

  static List<FallingParticle> _leaves() {
    final rnd = math.Random(11);
    return List.generate(
      14,
      (_) => FallingParticle(
        x: rnd.nextDouble() * width,
        y: rnd.nextDouble() * height,
        size: 3 + rnd.nextDouble() * 1.5,
        fallSpeed: 10 + rnd.nextDouble() * 8,
        drift: 6 + rnd.nextDouble() * 6,
        swayAmplitude: 8 + rnd.nextDouble() * 8,
        swayPeriod: 3 + rnd.nextDouble() * 2,
        phase: rnd.nextDouble() * 2 * math.pi,
        spin: (rnd.nextBool() ? 1 : -1) * (0.8 + rnd.nextDouble()),
      ),
    );
  }

  /// Sonnenschein: Glanz-Radius pulsiert sanft (Faktor 0,94…1,06).
  static double sunPulse(double t) => 1 + 0.06 * math.sin(2 * math.pi * t / 4);

  /// Rauch: [count] Wölkchen pro Kamin, die aufsteigen, mit dem Wind nach
  /// rechts ziehen, wachsen und verblassen.
  static List<SmokePuff> smokeAt(double t, {int count = 5}) {
    const life = 4.0;
    return [
      for (final (i, c) in chimneys.indexed)
        for (var k = 0; k < count; k++)
          () {
            final age = ((t + i * 1.3 + k * life / count) % life) / life;
            return (
              x: c.x + 10 * age + 1.5 * math.sin(age * 2 * math.pi + k),
              y: c.y - 2 - 26 * age,
              radius: 2 + 4.5 * age,
              opacity: 0.55 * (1 - age) * math.min(1, age * 6),
            );
          }(),
    ];
  }

  /// Glitzern auf dem See: Deckkraft (0…0,8) und Versatz je Strich.
  static ({double opacity, double dx}) glintAt(int index, double t) {
    final phase = index * 1.7;
    return (
      opacity: 0.4 + 0.4 * math.sin(2 * math.pi * t / 3.2 + phase),
      dx: 3 * math.sin(2 * math.pi * t / 6 + phase),
    );
  }

  /// Sternschnuppe: alle 9 s für 0,9 s. Liefert den Fortschritt 0…1 oder
  /// `null`, wenn gerade keine zu sehen ist.
  static double? shootingStarAt(double t) {
    const every = 9.0;
    const duration = 0.9;
    final p = (t - 2) % every;
    return p < duration ? p / duration : null;
  }

  /// Zwei Vögel, die alle 22 s über den Himmel ziehen und dabei flattern.
  /// `wing` liegt zwischen −1 (unten) und 1 (oben).
  static List<Bird> birdsAt(double t) {
    const every = 22.0;
    const crossing = 14.0;
    final p = t % every;
    if (p > crossing) return const [];
    final k = p / crossing;
    final x = -20 + (width + 40) * k;
    final y = 64 - 10 * math.sin(k * math.pi);
    return [
      (x: x, y: y, wing: math.sin(t * 2 * math.pi * 2.2)),
      (x: x - 16, y: y + 7, wing: math.sin(t * 2 * math.pi * 2.2 + 1.4)),
    ];
  }
}
