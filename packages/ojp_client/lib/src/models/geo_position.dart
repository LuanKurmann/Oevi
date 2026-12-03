import 'package:meta/meta.dart';

/// Geografische Position (WGS84).
@immutable
final class GeoPosition {
  /// Erstellt eine Position. Wirft [ArgumentError] bei ungültigen Werten.
  new({required this.latitude, required this.longitude}) {
    if (!isValid(latitude: latitude, longitude: longitude)) {
      throw ArgumentError('Ungültige Koordinaten: $latitude, $longitude');
    }
  }

  /// Erstellt eine Position oder `null`, falls die Werte ungültig sind.
  static GeoPosition? tryCreate({
    required double latitude,
    required double longitude,
  }) => isValid(latitude: latitude, longitude: longitude)
      ? GeoPosition(latitude: latitude, longitude: longitude)
      : null;

  /// Prüft, ob [latitude] und [longitude] gültige WGS84-Werte sind.
  static bool isValid({required double latitude, required double longitude}) =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;

  /// Breitengrad in Grad.
  final double latitude;

  /// Längengrad in Grad.
  final double longitude;

  /// Rundet auf [decimals] Nachkommastellen.
  ///
  /// Datenschutz: Mit 3 Stellen (Standard) liegt die Genauigkeit in der
  /// Schweiz bei rund 100 m. So wird nie der exakte Standort übertragen.
  GeoPosition rounded([int decimals = 3]) {
    RangeError.checkValueInInterval(decimals, 0, 7, 'decimals');
    double r(double v) => double.parse(v.toStringAsFixed(decimals));
    return GeoPosition(latitude: r(latitude), longitude: r(longitude));
  }

  @override
  bool operator ==(Object other) =>
      other is GeoPosition &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoPosition($latitude, $longitude)';
}
