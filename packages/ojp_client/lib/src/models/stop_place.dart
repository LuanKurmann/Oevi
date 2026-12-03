import 'package:meta/meta.dart';
import 'package:ojp_client/src/models/geo_position.dart';
import 'package:ojp_client/src/models/transport_mode.dart';

/// Eine Haltestelle (OJP `StopPlace`).
@immutable
final class StopPlace {
  /// Erstellt eine Haltestelle.
  const new({
    required this.id,
    required this.name,
    this.position,
    this.modes = const [],
    this.probability,
  });

  /// Stabile Referenz (`StopPlaceRef`, z. B. `8507000` oder eine SLOID).
  final String id;

  /// Offizieller Name (wird nie übersetzt).
  final String name;

  /// Position, falls geliefert.
  final GeoPosition? position;

  /// Verkehrsmittel, die hier halten.
  final List<TransportMode> modes;

  /// Trefferwahrscheinlichkeit der Suche (0–1), falls geliefert.
  final double? probability;

  @override
  bool operator ==(Object other) =>
      other is StopPlace &&
      other.id == id &&
      other.name == name &&
      other.position == position &&
      _listEquals(other.modes, modes) &&
      other.probability == probability;

  @override
  int get hashCode =>
      Object.hash(id, name, position, Object.hashAll(modes), probability);

  @override
  String toString() => 'StopPlace($id, $name)';
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
