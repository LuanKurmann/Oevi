import 'dart:math' as math;

import 'package:meta/meta.dart';

/// Zustand von Övi auf der Strecke zu einem Zeitpunkt.
@immutable
final class DrivePose {
  const new({
    required this.x,
    required this.velocity,
    required this.pitch,
    required this.bob,
    required this.wheelAngle,
    required this.spark,
  });

  /// Linke Kante des Wagens in Szenen-Einheiten (Szene ist 390 breit).
  final double x;

  /// Geschwindigkeit in Szenen-Einheiten pro Sekunde (≥ 0).
  final double velocity;

  /// Nicken des Wagenkastens in Radiant. Positiv = Nase nach unten
  /// (Bremsen), negativ = Nase nach oben (Anfahren).
  final double pitch;

  /// Kurzes Anheben über Schienenstösse (Szenen-Einheiten, ≤ 0).
  final double bob;

  /// Drehwinkel der Räder in Radiant (rollen ohne zu rutschen).
  final double wheelAngle;

  /// Funkt der Stromabnehmer gerade am Fahrdraht?
  final bool spark;

  bool get moving => velocity > 0.01;

  @override
  bool operator ==(Object other) =>
      other is DrivePose &&
      other.x == x &&
      other.velocity == velocity &&
      other.pitch == pitch &&
      other.bob == bob &&
      other.wheelAngle == wheelAngle &&
      other.spark == spark;

  @override
  int get hashCode => Object.hash(x, velocity, pitch, bob, wheelAngle, spark);

  @override
  String toString() =>
      'DrivePose(x: ${x.toStringAsFixed(1)}, v: ${velocity.toStringAsFixed(1)}, '
      'pitch: ${pitch.toStringAsFixed(4)})';
}

/// Fahrplan von Övi in der Kopfszene, physikalisch angenähert.
///
/// Ein endloser Zyklus (Zeit in Sekunden):
/// 1. fährt mit Reisegeschwindigkeit von links ein,
/// 2. bremst gleichmässig bis zum Halt, nickt dabei nach vorn und wippt
///    nach dem Stillstand gedämpft nach,
/// 3. steht am Halt ([dwell]),
/// 4. beschleunigt gleichmässig (Nase leicht nach oben) und fährt rechts
///    hinaus,
/// 5. kurze Pause ausserhalb des Bildes.
///
/// Die Räder rollen passend zur zurückgelegten Strecke, an Schienenstössen
/// hebt sich der Wagen kurz an.
abstract final class OeviDrive {
  /// Szenenbreite der SVGs.
  static const double sceneWidth = 390;

  /// Massstab des Wagens in der Szene (SVG 240 × 112).
  static const double scale = 0.46;

  /// Breite des Wagens in der Szene.
  static const double width = 240 * scale;

  /// Haltepunkt (linke Wagenkante). Muss mit `STOP_X` in
  /// design/tools/generate_svgs.py übereinstimmen.
  static const double stopX = 140;

  /// Start links und Ende rechts, jeweils ganz ausserhalb des Bildes.
  static const double startX = -width - 10;
  static const double endX = sceneWidth + 10;

  /// Reisegeschwindigkeit (Einheiten/s) und Beschleunigung (Einheiten/s²).
  static const double cruiseSpeed = 80;
  static const double acceleration = 40;

  /// Haltezeit und Pause ausserhalb des Bildes (s).
  static const double dwell = 3.5;
  static const double pause = 2;

  /// Radradius in der Szene (SVG-Radius 9).
  static const double wheelRadius = 9 * scale;

  /// Abstand der Schienenstösse und Lage der Drehgestelle (ab linker Kante).
  static const double jointSpacing = 46;
  static const List<double> bogieOffsets = [66 * scale, 174 * scale];

  // Abgeleitete Grössen.
  static const double _rampTime = cruiseSpeed / acceleration;
  static const double _rampDistance =
      cruiseSpeed * cruiseSpeed / (2 * acceleration);
  static const double _arriveCruiseTime =
      (stopX - startX - _rampDistance) / cruiseSpeed;

  /// Zeitpunkt, an dem Övi am Halt steht.
  static const double arriveTime = _arriveCruiseTime + _rampTime;

  /// Zeitpunkt der Abfahrt.
  static const double departTime = arriveTime + dwell;

  static const double _departCruiseTime =
      (endX - stopX - _rampDistance) / cruiseSpeed;

  /// Zeitpunkt, an dem Övi das Bild verlassen hat.
  static const double goneTime = departTime + _rampTime + _departCruiseTime;

  /// Dauer eines ganzen Zyklus (s).
  static const double cycle = goneTime + pause;

  /// Mitte der Haltezeit: Hier startet die Animation (Övi ist sofort zu
  /// sehen), und so steht er auf Standbildern.
  static const double standing = arriveTime + dwell / 2;

  // Nicken: Neigung bei voller Beschleunigung, Einschwingzeit,
  // Nachwippen nach dem Halt.
  static const double _pitchPerAccel = 0.016 / acceleration;
  static const double _leanTau = 0.25;
  static const double _settleTau = 0.45;
  static const double _settleFreq = 1.8; // Hz
  static const double _bumpHeight = 0.7;
  static const double _bumpWidth = 3;
  static const double _sparkSpacing = 137;

  /// Faltet [t] in den Zyklus (0 ≤ Ergebnis < [cycle]).
  static double phaseOf(double t) {
    final p = t % cycle;
    return p < 0 ? p + cycle : p;
  }

  /// Steht Övi bei [t] am Halt (dann kann er per Antippen abfahren)?
  static bool isStanding(double t) {
    final p = phaseOf(t);
    return p >= arriveTime && p < departTime;
  }

  /// Zustand zum Zeitpunkt [t] in Sekunden.
  static DrivePose poseAt(double t) {
    final p = phaseOf(t);
    final double x;
    final double v;
    final double pitch;
    const brakeLean = acceleration * _pitchPerAccel;

    if (p < _arriveCruiseTime) {
      x = startX + cruiseSpeed * p;
      v = cruiseSpeed;
      pitch = 0;
    } else if (p < arriveTime) {
      final tb = p - _arriveCruiseTime;
      x =
          startX +
          cruiseSpeed * _arriveCruiseTime +
          cruiseSpeed * tb -
          acceleration * tb * tb / 2;
      v = cruiseSpeed - acceleration * tb;
      pitch = brakeLean * (1 - math.exp(-tb / _leanTau));
    } else if (p < departTime) {
      final ts = p - arriveTime;
      final atStop = brakeLean * (1 - math.exp(-_rampTime / _leanTau));
      x = stopX;
      v = 0;
      pitch =
          atStop *
          math.exp(-ts / _settleTau) *
          math.cos(2 * math.pi * _settleFreq * ts);
    } else if (p < departTime + _rampTime) {
      final ta = p - departTime;
      x = stopX + acceleration * ta * ta / 2;
      v = acceleration * ta;
      pitch = -brakeLean * (1 - math.exp(-ta / _leanTau));
    } else if (p < goneTime) {
      final tc = p - departTime - _rampTime;
      final atRampEnd = -brakeLean * (1 - math.exp(-_rampTime / _leanTau));
      x = stopX + _rampDistance + cruiseSpeed * tc;
      v = cruiseSpeed;
      pitch = atRampEnd * math.exp(-tc / _leanTau);
    } else {
      x = endX;
      v = 0;
      pitch = 0;
    }

    final distance = x - startX;
    return DrivePose(
      x: x,
      velocity: v,
      pitch: pitch,
      bob: _bob(distance, v),
      wheelAngle: distance / wheelRadius,
      spark: v > cruiseSpeed * 0.5 && distance % _sparkSpacing < 2.5,
    );
  }

  /// Anheben über Schienenstösse: je Drehgestell ein kurzer Stoss, stärker
  /// bei höherer Geschwindigkeit.
  static double _bob(double distance, double v) {
    if (v <= 0) return 0;
    var bump = 0.0;
    for (final offset in bogieOffsets) {
      final d = (distance + offset) % jointSpacing;
      bump = math.max(bump, math.max(0, 1 - d / _bumpWidth));
    }
    return -_bumpHeight * bump * (v / cruiseSpeed);
  }
}
