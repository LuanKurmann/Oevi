import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/weather/domain/weather_source.dart';

/// Wetter ohne Netz: liefert [weather] oder (Standard) „offline“, damit die
/// Övi-Welt wie bisher der Jahreszeit folgt.
class FakeWeatherSource implements WeatherSource {
  new({this.weather, this.failure = Failure.offline});

  CurrentWeather? weather;
  Failure failure;
  final List<GeoPoint> requests = [];

  @override
  Future<Result<CurrentWeather>> current(GeoPoint position) async {
    requests.add(position);
    final w = weather;
    return w == null ? Result.err(failure) : Result.ok(w);
  }
}

/// Bewölkt bei 4 °C.
const CurrentWeather cloudy4 = (
  condition: WeatherCondition.cloudy,
  temperature: 4.2,
);
