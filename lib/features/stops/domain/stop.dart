import 'package:meta/meta.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';

/// Verkehrsmittel, wie Övi sie darstellt (je eigenes Piktogramm).
enum TransitMode {
  train,
  sbahn,
  tram,
  bus,
  ship,
  cablecar,
  funicular,
  cogwheel,
  metro,
  other;

  /// Liest den gespeicherten Namen, unbekannt → [other].
  static TransitMode fromName(String? name) =>
      values.firstWhere((m) => m.name == name, orElse: () => other);
}

/// Eine Haltestelle.
@immutable
final class Stop {
  const new({
    required this.id,
    required this.name,
    this.latitude,
    this.longitude,
    this.modes = const [],
  });

  /// Liest eine gespeicherte Haltestelle. Wirft [FormatException] bei
  /// unbrauchbaren Daten.
  factory fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! String || id.isEmpty || name is! String) {
      throw const FormatException('Haltestelle ohne id oder Name');
    }
    final modes = json['modes'];
    return Stop(
      id: id,
      name: name,
      latitude: (json['lat'] as num?)?.toDouble(),
      longitude: (json['lon'] as num?)?.toDouble(),
      modes: [
        if (modes is List)
          for (final m in modes) TransitMode.fromName(m as String?),
      ],
    );
  }

  /// Stabile Kennung (`StopPlaceRef`, z. B. `8507000`).
  final String id;

  /// Offizieller Name (wird nie übersetzt).
  final String name;

  final double? latitude;
  final double? longitude;

  /// Verkehrsmittel, die hier halten (kann leer sein).
  final List<TransitMode> modes;

  /// Hat die Haltestelle eine Position?
  bool get hasPosition => latitude != null && longitude != null;

  /// Position, falls bekannt.
  GeoPoint? get position =>
      hasPosition ? GeoPoint(latitude!, longitude!) : null;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    if (latitude != null) 'lat': latitude,
    if (longitude != null) 'lon': longitude,
    if (modes.isNotEmpty) 'modes': [for (final m in modes) m.name],
  };

  @override
  bool operator ==(Object other) =>
      other is Stop &&
      other.id == id &&
      other.name == name &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      _sameModes(other.modes, modes);

  @override
  int get hashCode =>
      Object.hash(id, name, latitude, longitude, Object.hashAll(modes));

  @override
  String toString() => 'Stop($id, $name)';
}

bool _sameModes(List<TransitMode> a, List<TransitMode> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
