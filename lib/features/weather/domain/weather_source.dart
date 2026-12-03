import 'package:oevi/core/result.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/weather/domain/weather_report.dart';

/// Aktuelles Wetter, wie eine Quelle es liefert.
typedef CurrentWeather = ({WeatherCondition condition, double? temperature});

/// Fragt das aktuelle Wetter an einem (bereits gerundeten) Ort ab.
abstract interface class WeatherSource {
  Future<Result<CurrentWeather>> current(GeoPoint position);
}

/// Letzter Wetterbericht (nur lokal).
abstract interface class WeatherCache {
  WeatherReport? load();
  Future<void> save(WeatherReport report);
}
