import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:oevi/features/oevi_world/domain/scene.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';

/// Ein Punkt in Szenen-Einheiten (Szene 390 × 220). Bewusst ohne
/// `dart:ui`, damit die Logik reines Dart bleibt.
typedef ScenePoint = ({double x, double y});

/// Bewölkungsgrad.
enum CloudCover { none, light, broken, overcast }

/// Welche bewegten Elemente eine Szene zeigt und wie stark.
@immutable
final class SceneEffects {
  const new({
    required this.sun,
    required this.moon,
    required this.stars,
    required this.cloudCover,
    required this.cloudShade,
    required this.skyDim,
    required this.birds,
    required this.snow,
    required this.rain,
    required this.lightning,
    required this.fog,
    required this.leaves,
    required this.smoke,
    required this.headlight,
  });

  /// Leitet die Effekte aus Tageszeit, Jahreszeit und Wetter ab.
  factory forScene(SceneState scene) {
    final night = scene.phase == DayPhase.night;
    final w = scene.weather;
    final cold = scene.season == Season.winter || w == WeatherCondition.snow;
    final autumn = scene.season == Season.autumn;
    final (
      double sky,
      CloudCover cover,
      double shade,
      double dim,
    ) = switch (w) {
      WeatherCondition.clear => (
        1.0,
        night ? CloudCover.none : CloudCover.light,
        0.0,
        0.0,
      ),
      WeatherCondition.cloudy => (0.55, CloudCover.broken, 0.25, 0.15),
      WeatherCondition.fog => (0.3, CloudCover.light, 0.1, 0.1),
      WeatherCondition.rain => (0.0, CloudCover.overcast, 0.6, 0.35),
      WeatherCondition.thunderstorm => (0.0, CloudCover.overcast, 0.85, 0.55),
      WeatherCondition.snow => (0.25, CloudCover.broken, 0.2, 0.1),
    };
    final calm = w == WeatherCondition.clear || w == WeatherCondition.cloudy;
    return SceneEffects(
      sun: night ? 0 : sky,
      moon: night ? sky : 0,
      stars: night ? (w == WeatherCondition.cloudy ? 0.35 : sky) : 0,
      cloudCover: cover,
      cloudShade: shade,
      skyDim: dim,
      birds: !night && !cold && calm,
      snow: w == WeatherCondition.snow,
      rain: switch (w) {
        WeatherCondition.rain => 0.7,
        WeatherCondition.thunderstorm => 1,
        _ => 0,
      },
      lightning: w == WeatherCondition.thunderstorm,
      fog: w == WeatherCondition.fog,
      leaves: autumn && calm,
      smoke: cold || autumn || night || w == WeatherCondition.fog,
      headlight: w.isGloomy || w == WeatherCondition.fog,
    );
  }

  /// Sichtbarkeit von Sonne, Mond und Sternen (0…1).
  final double sun;
  final double moon;
  final double stars;

  final CloudCover cloudCover;

  /// Wie grau die Wolken sind (0 weiss … 1 dunkelgrau).
  final double cloudShade;

  /// Wie stark der Himmel abgedunkelt wird (0…1).
  final double skyDim;

  final bool birds;
  final bool snow;

  /// Regenstärke (0 = kein Regen, 1 = Gewitterguss).
  final double rain;
  final bool lightning;
  final bool fog;
  final bool leaves;
  final bool smoke;

  /// Övi fährt mit Licht (Regen, Gewitter, Nebel).
  final bool headlight;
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

/// Ein Nebelband, das langsam seitlich zieht.
typedef FogBand = ({double x, double y, double width, double height});

/// Ein Regentropfen-Spritzer auf dem See (Ring, der wächst und verblasst).
typedef Splash = ({double x, double y, double radius, double opacity});

/// Blitz: Helligkeit des Aufleuchtens (0…1) und, solange er sichtbar ist,
/// der Zickzack-Pfad des Blitzes.
typedef Lightning = ({double flash, List<ScenePoint>? bolt});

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
  static final List<FallingParticle> raindrops = _rain();
  static final List<Cloud> extraClouds = _extraClouds();
  static final List<Cloud> overcastClouds = _overcast();

  /// Wolken je Bewölkungsgrad.
  static List<Cloud> cloudsFor(CloudCover cover) => switch (cover) {
    CloudCover.none => const [],
    CloudCover.light => clouds,
    CloudCover.broken => [...clouds, ...extraClouds],
    CloudCover.overcast => overcastClouds,
  };

  static List<Cloud> _extraClouds() => const [
    Cloud(startX: 110, y: 52, scale: 1.2, speed: 3.8, opacity: 0.9),
    Cloud(startX: 250, y: 30, scale: 1.1, speed: 5.2, opacity: 0.9),
    Cloud(startX: -20, y: 18, scale: 0.9, speed: 4.4, opacity: 0.8),
  ];

  /// Geschlossene Wolkendecke aus grossen, überlappenden Wolken.
  static List<Cloud> _overcast() => [
    for (var i = 0; i < 10; i++)
      Cloud(
        startX: i * 52.0 - 60,
        y: 8.0 + (i % 3) * 14,
        scale: 1.6 + (i % 2) * 0.5,
        speed: 6 + (i % 3) * 1.5,
        opacity: 0.95,
      ),
  ];

  static List<FallingParticle> _rain() {
    final rnd = math.Random(23);
    return List.generate(
      140,
      (_) => FallingParticle(
        x: rnd.nextDouble() * width,
        y: rnd.nextDouble() * height,
        size: 6 + rnd.nextDouble() * 5,
        fallSpeed: 200 + rnd.nextDouble() * 90,
        drift: 45,
        swayAmplitude: 0,
        swayPeriod: 1,
        phase: 0,
        spin: 0,
      ),
    );
  }

  /// Richtung der Regenstriche (Einheitsvektor, mit dem Wind nach rechts).
  static ScenePoint get rainDirection {
    const len = 248.0; // ~ Länge von (45, 245)
    return (x: 45 / len, y: 245 / len);
  }

  /// Nebelbänder über Bergen, See und Gleis.
  static List<FogBand> fogAt(double t) {
    const bands = [
      (y: 112.0, speed: 5.0, w: 280.0, h: 22.0),
      (y: 146.0, speed: -3.5, w: 320.0, h: 16.0),
      (y: 176.0, speed: 4.0, w: 260.0, h: 12.0),
      (y: 128.0, speed: -2.5, w: 220.0, h: 14.0),
    ];
    return [
      for (final (i, b) in bands.indexed)
        (
          x: (i * 140 + b.speed * t) % (width + b.w) - b.w / 2,
          y: b.y,
          width: b.w,
          height: b.h,
        ),
    ];
  }

  /// Regenspritzer auf dem See; jeder Spritzer erscheint pro Durchgang an
  /// einer neuen Stelle.
  static List<Splash> splashesAt(double t, {int count = 14}) {
    const period = 0.9;
    return [
      for (var i = 0; i < count; i++)
        () {
          final shifted = t + i * period / count;
          final cycle = (shifted / period).floor();
          final age = (shifted % period) / period;
          return (
            x: 8 + _noise(i * 31 + cycle) * (width - 16),
            y: 180 + _noise(i * 17 + cycle * 7) * 9,
            radius: 0.6 + 3.2 * age,
            opacity: 0.6 * (1 - age),
          );
        }(),
    ];
  }

  /// Blitz alle 7 s: zweimaliges Aufleuchten, dann Abklingen. Jeder Blitz
  /// schlägt an einer anderen Stelle ein.
  static Lightning lightningAt(double t) {
    const every = 7.0;
    final shifted = t - 1.5;
    final cycle = (shifted / every).floor();
    final p = shifted - cycle * every;
    final double flash;
    if (p < 0.08) {
      flash = 1;
    } else if (p < 0.16) {
      flash = 0.25;
    } else if (p < 0.24) {
      flash = 0.85;
    } else {
      flash = 0.85 * math.exp(-(p - 0.24) / 0.12);
    }
    if (flash < 0.02) return (flash: 0, bolt: null);
    final x0 = 70 + _noise(cycle) * 240;
    final bolt = <ScenePoint>[(x: x0, y: 34)];
    var x = x0;
    for (var k = 1; k <= 6; k++) {
      x += (_noise(cycle * 13 + k) - 0.5) * 18;
      bolt.add((x: x, y: 34 + k * 13.0));
    }
    return (flash: flash, bolt: flash > 0.4 ? bolt : null);
  }

  /// Deterministisches Rauschen 0…1 (gleiches [n] → gleicher Wert).
  static double _noise(int n) {
    final v = math.sin(n * 12.9898 + 78.233) * 43758.5453;
    return v - v.floorToDouble();
  }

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
