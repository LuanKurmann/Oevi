import 'dart:math' as math;

import 'package:meta/meta.dart';

/// Ein Punkt auf der Erde (WGS84, Grad).
@immutable
final class GeoPoint {
  const new(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// Mittlerer Erdradius in Metern.
  static const double earthRadius = 6371008.8;

  /// Luftlinie zu [other] in Metern (Haversine).
  double distanceTo(GeoPoint other) {
    final dLat = _rad(other.latitude - latitude);
    final dLon = _rad(other.longitude - longitude);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(_rad(latitude)) *
            math.cos(_rad(other.latitude)) *
            math.pow(math.sin(dLon / 2), 2);
    return 2 * earthRadius * math.asin(math.min(1, math.sqrt(a)));
  }

  /// Richtung zu [other] in Grad (0 = Norden, 90 = Osten).
  double bearingTo(GeoPoint other) {
    final lat1 = _rad(latitude);
    final lat2 = _rad(other.latitude);
    final dLon = _rad(other.longitude - longitude);
    final y = math.sin(dLon) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  }

  /// Auf [decimals] Nachkommastellen gerundet (3 ≈ 100 m in der Schweiz).
  GeoPoint rounded([int decimals = 3]) {
    double r(double v) => double.parse(v.toStringAsFixed(decimals));
    return GeoPoint(r(latitude), r(longitude));
  }

  static double _rad(double degrees) => degrees * math.pi / 180;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoPoint($latitude, $longitude)';
}
