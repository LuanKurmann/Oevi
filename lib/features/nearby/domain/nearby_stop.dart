import 'package:meta/meta.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';

/// Eine Haltestelle mit Entfernung und Richtung vom eigenen Standort.
@immutable
final class NearbyStop {
  const new({
    required this.stop,
    required this.distanceMeters,
    required this.bearing,
  });

  final Stop stop;

  /// Luftlinie in Metern.
  final double distanceMeters;

  /// Richtung in Grad (0 = Norden, 90 = Osten).
  final double bearing;

  /// Gehzeit in ganzen Minuten (rund 4,8 km/h, Luftlinie × 1,25 für
  /// Umwege), mindestens 1.
  int get walkingMinutes {
    final minutes = (distanceMeters * 1.25 / 80).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  @override
  bool operator ==(Object other) =>
      other is NearbyStop &&
      other.stop == stop &&
      other.distanceMeters == distanceMeters &&
      other.bearing == bearing;

  @override
  int get hashCode => Object.hash(stop, distanceMeters, bearing);

  @override
  String toString() => 'NearbyStop(${stop.name}, ${distanceMeters.round()} m)';
}

/// Sortiert [stops] nach Entfernung zu [here]. Haltestellen ohne Position
/// fallen weg, doppelte (gleiche ID) zählen einmal.
List<NearbyStop> rankNearby(GeoPoint here, Iterable<Stop> stops, {int? max}) {
  final seen = <String>{};
  final result = <NearbyStop>[
    for (final s in stops)
      if (s.position case final p? when seen.add(s.id))
        NearbyStop(
          stop: s,
          distanceMeters: here.distanceTo(p),
          bearing: here.bearingTo(p),
        ),
  ]..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  return max == null || result.length <= max ? result : result.sublist(0, max);
}

/// Entfernung für die Anzeige: bis 1 km auf 10 m gerundet, darüber in km
/// (eine Nachkommastelle bis 10 km).
({int? meters, double? kilometers}) displayDistance(double meters) {
  if (meters < 995) {
    final rounded = (meters / 10).round() * 10;
    return (meters: rounded < 10 ? 10 : rounded, kilometers: null);
  }
  final km = meters / 1000;
  return (
    meters: null,
    kilometers: km < 10 ? (km * 10).round() / 10 : km.roundToDouble(),
  );
}
