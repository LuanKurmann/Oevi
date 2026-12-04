import 'package:meta/meta.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/stops/domain/stop.dart';

/// Eine gespeicherte Lieblings-Haltestelle (nur lokal auf dem Gerät).
@immutable
final class Favorite {
  const new({
    required this.stop,
    this.label,
    this.emoji,
    this.filter = DepartureFilter.none,
  });

  factory fromJson(Map<String, Object?> json) {
    final stop = json['stop'];
    if (stop is! Map<String, Object?>) {
      throw const FormatException('Favorit ohne Haltestelle');
    }
    final filter = json['filter'];
    return Favorite(
      stop: Stop.fromJson(stop),
      label: json['label'] as String?,
      emoji: json['emoji'] as String?,
      filter: filter is Map<String, Object?>
          ? DepartureFilter.fromJson(filter)
          : DepartureFilter.none,
    );
  }

  final Stop stop;

  /// Eigener Name („Zuhause“), sonst der Haltestellenname.
  final String? label;

  /// Eigenes Symbol („🏠“).
  final String? emoji;

  /// Nur diese Abfahrten zeigen (z. B. nur Tram 9).
  final DepartureFilter filter;

  String get id => stop.id;

  /// Anzeigename: eigener Name oder Haltestellenname.
  String get title {
    final l = label?.trim();
    return l == null || l.isEmpty ? stop.name : l;
  }

  /// Hat einen eigenen Namen (dann zeigt die Karte zusätzlich den
  /// Haltestellennamen).
  bool get hasCustomLabel => title != stop.name;

  Favorite copyWith({
    Stop? stop,
    String? label,
    String? emoji,
    DepartureFilter? filter,
    bool clearLabel = false,
    bool clearEmoji = false,
  }) => Favorite(
    stop: stop ?? this.stop,
    label: clearLabel ? null : label ?? this.label,
    emoji: clearEmoji ? null : emoji ?? this.emoji,
    filter: filter ?? this.filter,
  );

  Map<String, Object?> toJson() => {
    'stop': stop.toJson(),
    if (label != null) 'label': label,
    if (emoji != null) 'emoji': emoji,
    if (filter.isActive) 'filter': filter.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is Favorite &&
      other.stop == stop &&
      other.label == label &&
      other.emoji == emoji &&
      other.filter == filter;

  @override
  int get hashCode => Object.hash(stop, label, emoji, filter);

  @override
  String toString() => 'Favorite(${stop.id}, $title)';
}

/// Auswahl an Symbolen für Favoriten.
const favoriteEmojis = ['🏠', '💼', '🎓', '🏋️', '❤️', '🛒', '🏔️', '⭐'];

/// Speicher für Favoriten (nur lokal auf dem Gerät).
abstract interface class FavoritesRepository {
  List<Favorite> load();
  Future<void> save(List<Favorite> favorites);
}

/// Verschiebt den Eintrag an [from] nach [to] (Index nach dem Entfernen).
List<Favorite> moveFavorite(List<Favorite> list, int from, int to) {
  if (from < 0 || from >= list.length) return list;
  final result = List.of(list);
  final item = result.removeAt(from);
  result.insert(to.clamp(0, result.length), item);
  return List.unmodifiable(result);
}
