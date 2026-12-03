import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/weather/domain/weather_report.dart';
import 'package:oevi/features/weather/domain/weather_source.dart';

/// Aktuelles Wetter von Open-Meteo (kein Key, CC BY 4.0). Für die Schweiz
/// rechnet Open-Meteo mit den Modellen von MeteoSchweiz (ICON-CH).
///
/// Gesendet werden nur die gerundeten Koordinaten einer Haltestelle,
/// keine Kennungen, kein Standort des Geräts.
class OpenMeteoWeatherSource implements WeatherSource {
  new(this._client, {Uri? endpoint, this.timeout = const Duration(seconds: 8)})
    : endpoint = endpoint ?? defaultEndpoint;

  static final Uri defaultEndpoint = Uri.parse(
    'https://api.open-meteo.com/v1/forecast',
  );

  final http.Client _client;
  final Uri endpoint;
  final Duration timeout;

  /// Anfrage-URL für [position] (sichtbar für Tests).
  Uri uriFor(GeoPoint position) => endpoint.replace(
    queryParameters: {
      'latitude': position.latitude.toStringAsFixed(2),
      'longitude': position.longitude.toStringAsFixed(2),
      'current': 'weather_code,temperature_2m',
    },
  );

  @override
  Future<Result<CurrentWeather>> current(GeoPoint position) async {
    final http.Response response;
    try {
      response = await _client
          .get(uriFor(position), headers: {'User-Agent': 'Oevi-App'})
          .timeout(timeout);
    } on TimeoutException {
      return const Result.err(Failure.offline);
    } on http.ClientException {
      return const Result.err(Failure.offline);
    }
    final code = response.statusCode;
    if (code == 429) return const Result.err(Failure.rateLimited);
    if (code >= 500) return const Result.err(Failure.serviceUnavailable);
    if (code < 200 || code >= 300) return const Result.err(Failure.invalidData);
    return parseOpenMeteo(
      utf8.decode(response.bodyBytes, allowMalformed: true),
    );
  }
}

/// Liest `current.weather_code` und `current.temperature_2m`.
Result<CurrentWeather> parseOpenMeteo(String body) {
  try {
    final json = jsonDecode(body);
    if (json is! Map<String, Object?> || json['error'] == true) {
      return const Result.err(Failure.invalidData);
    }
    final current = json['current'];
    if (current is! Map<String, Object?>) {
      return const Result.err(Failure.invalidData);
    }
    final code = current['weather_code'];
    final condition = code is num ? conditionFromWmo(code.toInt()) : null;
    if (condition == null) return const Result.err(Failure.invalidData);
    final temp = current['temperature_2m'];
    return Result.ok((
      condition: condition,
      temperature: temp is num ? temp.toDouble() : null,
    ));
  } on FormatException {
    return const Result.err(Failure.invalidData);
  }
}
