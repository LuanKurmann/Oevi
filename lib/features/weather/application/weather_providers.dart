import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/weather/data/open_meteo_weather_source.dart';
import 'package:oevi/features/weather/data/weather_repository.dart';
import 'package:oevi/features/weather/domain/weather_report.dart';
import 'package:oevi/features/weather/domain/weather_source.dart';

/// Wetterquelle (in Tests austauschbar, Tests fragen nie das echte Netz).
final weatherSourceProvider = Provider<WeatherSource>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  // Über den Övi-Server, falls gebaut mit OEVI_SERVER: Open-Meteo sieht
  // dann nicht die IP-Adressen der Geräte.
  return OpenMeteoWeatherSource(
    client,
    endpoint: ref.watch(appConfigProvider).weatherEndpoint,
  );
});

final weatherCacheProvider = Provider<WeatherCache>(
  (ref) => SharedPrefsWeatherCache(ref.watch(sharedPreferencesProvider)),
);

final weatherRepositoryProvider = Provider<CachedWeatherRepository>(
  (ref) => CachedWeatherRepository(
    source: ref.watch(weatherSourceProvider),
    cache: ref.watch(weatherCacheProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Ort fürs Wetter: erste Lieblingshaltestelle, gerundet auf ≈ 1 km.
/// `null`, wenn ausgeschaltet oder keine Favoriten → keine Abfrage.
final weatherPositionProvider = Provider<GeoPoint?>((ref) {
  if (!ref.watch(settingsControllerProvider.select((s) => s.liveWeather))) {
    return null;
  }
  return weatherPositionFor(ref.watch(favoritesProvider));
});

/// Aktuelles Wetter oder `null` (aus, keine Favoriten, keine Daten).
///
/// Neu geladen wird über `ref.invalidate` (z. B. von der Kopfszene); der
/// Cache sorgt dafür, dass höchstens stündlich wirklich gefragt wird.
final liveWeatherProvider = FutureProvider<WeatherReport?>((ref) async {
  final position = ref.watch(weatherPositionProvider);
  if (position == null) return null;
  final result = await ref.read(weatherRepositoryProvider).load(position);
  return result.valueOrNull;
});
