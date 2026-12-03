import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/oevi_world/domain/scene.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/features/weather/application/weather_providers.dart';

/// Wetter-Vorschau aus den Einstellungen: `null` = automatisch.
///
/// Bewusst nicht gespeichert – sie dient zum Ausprobieren und gilt bis zum
/// Neustart der App.
final weatherPreviewProvider =
    NotifierProvider<WeatherPreview, WeatherCondition?>(WeatherPreview.new);

class WeatherPreview extends Notifier<WeatherCondition?> {
  @override
  WeatherCondition? build() => null;

  // Ein Setter passt nicht, da `null` (automatisch) ein gültiger Wert ist.
  // ignore: use_setters_to_change_properties
  void select(WeatherCondition? weather) => state = weather;
}

/// Aktuelle Szene der Övi-Welt: Tageszeit aus der lokalen Uhrzeit, Wetter
/// aus der Vorschau, sonst echt (erste Lieblingshaltestelle), sonst aus der
/// Jahreszeit.
final sceneProvider = Provider<SceneState>((ref) {
  final scene = resolveScene(ref.watch(clockProvider)().toLocal());
  final weather =
      ref.watch(weatherPreviewProvider) ??
      ref.watch(liveWeatherProvider).value?.condition;
  return weather == null ? scene : scene.withWeather(weather);
});
