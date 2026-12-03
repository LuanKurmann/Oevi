import 'dart:math' as math;

import 'package:meta/meta.dart';

/// Position von Övi auf der Strecke zu einem Zeitpunkt des Fahrzyklus.
@immutable
final class DrivePose {
  const new({required this.x, required this.bob, required this.moving});

  /// Linke Kante von Övi in Szenen-Einheiten (Szene ist 390 breit).
  final double x;

  /// Kleines Ruckeln nach oben (Szenen-Einheiten, ≤ 0), nur während der Fahrt.
  final double bob;

  /// Fährt Övi gerade?
  final bool moving;

  @override
  bool operator ==(Object other) =>
      other is DrivePose &&
      other.x == x &&
      other.bob == bob &&
      other.moving == moving;

  @override
  int get hashCode => Object.hash(x, bob, moving);

  @override
  String toString() => 'DrivePose(x: $x, bob: $bob, moving: $moving)';
}

/// Fahrplan von Övi in der Kopfszene – ein endloser Zyklus:
///
/// 1. fährt von links ein und bremst bis zum Halt ([arriveEnd])
/// 2. steht am Halt ([departStart])
/// 3. beschleunigt und fährt rechts hinaus ([departEnd])
/// 4. kurze Pause ausserhalb des Bildes, dann von vorn
abstract final class OeviDrive {
  /// Szenenbreite der SVGs.
  static const double sceneWidth = 390;

  /// Breite von Övi in der Szene (240 × 0,46).
  static const double width = 110.4;

  /// Haltepunkt. Muss mit `STOP_X` in design/tools/generate_svgs.py
  /// übereinstimmen (statisches Bild = Halt).
  static const double stopX = 140;

  /// Startpunkt links ausserhalb des Bildes.
  static const double startX = -width - 10;

  /// Endpunkt rechts ausserhalb des Bildes.
  static const double endX = sceneWidth + 10;

  /// Dauer eines ganzen Zyklus.
  static const Duration cycle = Duration(seconds: 14);

  /// Anteile des Zyklus (0…1).
  static const double arriveEnd = 0.3;
  static const double departStart = 0.55;
  static const double departEnd = 0.8;

  /// Mitte der Haltezeit – hier startet die Animation, damit Övi beim
  /// Öffnen sofort sichtbar ist.
  static const double standing = (arriveEnd + departStart) / 2;

  /// Ruckel-Frequenz während der Fahrt (Ausschläge pro Zyklus).
  static const int _bobsPerCycle = 70;
  static const double _bobHeight = 1.2;

  /// Pose zum Zeitpunkt [t] (0…1, wird in den Bereich gefaltet).
  static DrivePose poseAt(double t) {
    final p = t - t.floorToDouble();
    final bob = -_bobHeight * math.sin(p * math.pi * _bobsPerCycle).abs();
    if (p < arriveEnd) {
      final k = _easeOutCubic(p / arriveEnd);
      return DrivePose(
        x: startX + (stopX - startX) * k,
        bob: bob,
        moving: true,
      );
    }
    if (p < departStart) {
      return const DrivePose(x: stopX, bob: 0, moving: false);
    }
    if (p < departEnd) {
      final k = _easeInCubic((p - departStart) / (departEnd - departStart));
      return DrivePose(x: stopX + (endX - stopX) * k, bob: bob, moving: true);
    }
    return const DrivePose(x: endX, bob: 0, moving: false);
  }

  /// Steht Övi bei [t] am Halt (dann kann er per Antippen abfahren)?
  static bool isStanding(double t) {
    final p = t - t.floorToDouble();
    return p >= arriveEnd && p < departStart;
  }

  static double _easeOutCubic(double x) => 1 - math.pow(1 - x, 3).toDouble();
  static double _easeInCubic(double x) => x * x * x;
}
