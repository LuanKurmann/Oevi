import 'package:oevi/features/oevi_world/domain/scene.dart';

/// Wetterlage der Övi-Welt.
///
/// Kommt aus echten Wetterdaten für die erste Lieblingshaltestelle
/// (`liveWeatherProvider`), sonst aus der Jahreszeit oder der Vorschau.
enum WeatherCondition {
  clear,
  cloudy,
  fog,
  rain,
  thunderstorm,
  snow;

  /// Annahme ohne Wetterdaten: im Winter Schnee, sonst schön.
  static WeatherCondition seasonalDefault(Season season) =>
      season == Season.winter ? snow : clear;

  /// Nass und ungemütlich – Övi schaut besorgt.
  bool get isGloomy => this == rain || this == thunderstorm;
}
