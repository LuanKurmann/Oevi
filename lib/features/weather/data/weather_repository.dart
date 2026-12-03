import 'dart:convert';

import 'package:oevi/core/result.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/weather/domain/weather_report.dart';
import 'package:oevi/features/weather/domain/weather_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Wetter mit Cache: höchstens einmal pro Stunde und Ort eine Abfrage.
/// Ohne Netz bleibt ein bis zu 6 Stunden alter Bericht gültig.
class CachedWeatherRepository {
  new({required this._source, required this._cache, required this._clock});

  final WeatherSource _source;
  final WeatherCache _cache;
  final DateTime Function() _clock;
  Future<Result<WeatherReport>>? _inFlight;

  /// Wetter für [position] (bereits gerundet).
  Future<Result<WeatherReport>> load(GeoPoint position) {
    final now = _clock().toUtc();
    final cached = _cache.load();
    if (cached != null && cached.isUsableFor(position, now, weatherMaxAge)) {
      return Future.syncValue(Result.ok(cached));
    }
    return _inFlight ??= _fetch(
      position,
      now,
      cached,
    ).whenComplete(() => _inFlight = null);
  }

  Future<Result<WeatherReport>> _fetch(
    GeoPoint position,
    DateTime now,
    WeatherReport? cached,
  ) async {
    final result = await _source.current(position);
    switch (result) {
      case Ok(:final value):
        final report = WeatherReport(
          condition: value.condition,
          temperature: value.temperature,
          position: position,
          fetchedAt: now,
        );
        await _cache.save(report);
        return Result.ok(report);
      case Err(:final failure):
        if (cached != null &&
            cached.isUsableFor(position, now, weatherStaleLimit)) {
          return Result.ok(cached);
        }
        return Result.err(failure);
    }
  }
}

/// Letzter Wetterbericht in den SharedPreferences.
class SharedPrefsWeatherCache implements WeatherCache {
  new(this._prefs);

  static const key = 'weather.cache.v1';

  final SharedPreferences _prefs;

  @override
  WeatherReport? load() {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return WeatherReport.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object {
      // Kaputter Eintrag: lieber neu fragen als abstürzen.
      return null;
    }
  }

  @override
  Future<void> save(WeatherReport report) =>
      _prefs.setString(key, jsonEncode(report.toJson()));
}
