import 'package:meta/meta.dart';

/// Tageszeit-Phase der Övi-Welt.
enum DayPhase { dawn, day, dusk, night }

/// Jahreszeit der Övi-Welt (meteorologisch).
enum Season { spring, summer, autumn, winter }

/// Zustand der Kopfszene. Reine Daten, keine Abhängigkeit zu Flutter.
@immutable
final class SceneState {
  const new({required this.phase, required this.season});

  final DayPhase phase;
  final Season season;

  /// Övi schläft nachts.
  bool get mascotSleeping => phase == DayPhase.night;

  /// Asset-Name der Szene (ohne Pfad).
  ///
  /// Morgendämmerung und Abend nutzen vorerst die Tagesszene; eigene Szenen
  /// folgen mit den Rive-Animationen.
  String get assetName => switch ((phase, season)) {
    (DayPhase.night, _) => 'night',
    (_, Season.winter) => 'day_winter',
    _ => 'day_summer',
  };

  @override
  bool operator ==(Object other) =>
      other is SceneState && other.phase == phase && other.season == season;

  @override
  int get hashCode => Object.hash(phase, season);

  @override
  String toString() => 'SceneState(${phase.name}, ${season.name})';
}

/// Bestimmt Tageszeit und Jahreszeit aus der **lokalen** Uhrzeit.
///
/// Feste Grenzen statt astronomischer Berechnung: einfach, nachvollziehbar
/// und ohne Standortdaten.
/// - Morgendämmerung 05:00–07:59, Tag 08:00–17:59, Abend 18:00–21:59,
///   Nacht 22:00–04:59
/// - Frühling März–Mai, Sommer Juni–August, Herbst September–November,
///   Winter Dezember–Februar
SceneState resolveScene(DateTime localTime) {
  final h = localTime.hour;
  final phase = switch (h) {
    >= 5 && < 8 => DayPhase.dawn,
    >= 8 && < 18 => DayPhase.day,
    >= 18 && < 22 => DayPhase.dusk,
    _ => DayPhase.night,
  };
  final season = switch (localTime.month) {
    3 || 4 || 5 => Season.spring,
    6 || 7 || 8 => Season.summer,
    9 || 10 || 11 => Season.autumn,
    _ => Season.winter,
  };
  return SceneState(phase: phase, season: season);
}
