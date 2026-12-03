import 'package:meta/meta.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';

/// Tageszeit-Phase der Övi-Welt.
enum DayPhase { dawn, day, dusk, night }

/// Jahreszeit der Övi-Welt (meteorologisch).
enum Season { spring, summer, autumn, winter }

/// Zustand der Kopfszene. Reine Daten, keine Abhängigkeit zu Flutter.
@immutable
final class SceneState {
  const new({
    required this.phase,
    required this.season,
    this.weather = WeatherCondition.clear,
  });

  final DayPhase phase;
  final Season season;
  final WeatherCondition weather;

  /// Övi schläft nachts.
  bool get mascotSleeping => phase == DayPhase.night;

  /// Stimmung von Övi: schläft nachts, ist bei Regen und Gewitter besorgt.
  String get mascotMood => switch (this) {
    _ when mascotSleeping => 'sleeping',
    _ when weather.isGloomy => 'worried',
    _ => 'happy',
  };

  /// Dieselbe Szene mit anderem Wetter.
  SceneState withWeather(WeatherCondition weather) =>
      SceneState(phase: phase, season: season, weather: weather);

  /// Asset-Name der Szene (ohne Pfad).
  ///
  /// Morgendämmerung und Abend nutzen vorerst die Tagesszene; eigene Szenen
  /// folgen mit den Rive-Animationen.
  /// Bei Schneefall ist auch ausserhalb des Winters alles weiss.
  String get assetName => switch ((phase, season, weather)) {
    (DayPhase.night, _, _) => 'night',
    (_, Season.winter, _) || (_, _, WeatherCondition.snow) => 'day_winter',
    _ => 'day_summer',
  };

  @override
  bool operator ==(Object other) =>
      other is SceneState &&
      other.phase == phase &&
      other.season == season &&
      other.weather == weather;

  @override
  int get hashCode => Object.hash(phase, season, weather);

  @override
  String toString() =>
      'SceneState(${phase.name}, ${season.name}, ${weather.name})';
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
  return SceneState(
    phase: phase,
    season: season,
    weather: WeatherCondition.seasonalDefault(season),
  );
}
