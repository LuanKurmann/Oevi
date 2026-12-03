import 'package:meta/meta.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';

/// Wie alt ein Wetterbericht höchstens sein darf, bevor neu gefragt wird.
const Duration weatherMaxAge = Duration(hours: 1);

/// Ohne Netz gilt ein älterer Bericht noch so lange als Stimmung.
const Duration weatherStaleLimit = Duration(hours: 6);

/// Aktuelles Wetter an einem (gerundeten) Ort. Nur Stimmung für die
/// Övi-Welt, keine Vorhersage.
@immutable
final class WeatherReport {
  const new({
    required this.condition,
    required this.position,
    required this.fetchedAt,
    this.temperature,
  });

  /// Liest einen gespeicherten Bericht. Wirft [FormatException].
  factory fromJson(Map<String, Object?> json) {
    final condition = WeatherCondition.values
        .where((c) => c.name == json['condition'])
        .firstOrNull;
    final lat = json['lat'];
    final lon = json['lon'];
    final fetched = DateTime.tryParse(json['fetchedAt'] as String? ?? '');
    if (condition == null || lat is! num || lon is! num || fetched == null) {
      throw const FormatException('Wetterbericht unvollständig');
    }
    return WeatherReport(
      condition: condition,
      position: GeoPoint(lat.toDouble(), lon.toDouble()),
      fetchedAt: fetched,
      temperature: (json['temp'] as num?)?.toDouble(),
    );
  }

  final WeatherCondition condition;

  /// Ort der Abfrage (bereits gerundet).
  final GeoPoint position;

  /// Zeitpunkt der Abfrage (UTC).
  final DateTime fetchedAt;

  /// Lufttemperatur in °C, falls geliefert.
  final double? temperature;

  /// Jünger als [maxAge] und für denselben Ort?
  bool isUsableFor(GeoPoint at, DateTime now, Duration maxAge) =>
      position == at && now.difference(fetchedAt) < maxAge;

  Map<String, Object?> toJson() => {
    'condition': condition.name,
    'lat': position.latitude,
    'lon': position.longitude,
    'fetchedAt': fetchedAt.toUtc().toIso8601String(),
    if (temperature != null) 'temp': temperature,
  };

  @override
  bool operator ==(Object other) =>
      other is WeatherReport &&
      other.condition == condition &&
      other.position == position &&
      other.fetchedAt == fetchedAt &&
      other.temperature == temperature;

  @override
  int get hashCode => Object.hash(condition, position, fetchedAt, temperature);

  @override
  String toString() => 'WeatherReport(${condition.name}, $temperature °C)';
}

/// Wetter nach WMO-Code (wie ihn Open-Meteo liefert).
///
/// https://open-meteo.com/en/docs → „WMO Weather interpretation codes“.
WeatherCondition? conditionFromWmo(int code) => switch (code) {
  0 || 1 => WeatherCondition.clear,
  2 || 3 => WeatherCondition.cloudy,
  45 || 48 => WeatherCondition.fog,
  >= 51 && <= 67 || >= 80 && <= 82 => WeatherCondition.rain,
  >= 71 && <= 77 || 85 || 86 => WeatherCondition.snow,
  95 || 96 || 99 => WeatherCondition.thunderstorm,
  _ => null,
};

/// Ort für das Wetter: die erste Lieblingshaltestelle mit Position, auf
/// 2 Nachkommastellen (≈ 1 km) gerundet. Nie der Gerätestandort.
GeoPoint? weatherPositionFor(Iterable<Favorite> favorites) {
  for (final f in favorites) {
    if (f.stop.position case final p?) return p.rounded(2);
  }
  return null;
}
