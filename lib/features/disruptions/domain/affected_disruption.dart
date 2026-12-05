import 'package:meta/meta.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/stops/domain/stop.dart';

/// Eine Störung samt den Favoriten, die sie betrifft.
@immutable
final class AffectedDisruption {
  const new({
    required this.disruption,
    required this.favorites,
    this.lineModes = const {},
  });

  final Disruption disruption;

  /// Betroffene Favoriten (in der Reihenfolge der Favoritenliste).
  final List<Favorite> favorites;

  /// Verkehrsmittel je Liniennamen, soweit aus den Tafeln bekannt (für die
  /// Farbe der Linien-Schilder).
  final Map<String, TransitMode> lineModes;
}

/// Führt die Meldungen der Tafeln aller Favoriten zusammen: jede Meldung
/// einmal, mit allen betroffenen Favoriten; laufende zuerst.
///
/// [network] sind zusätzliche Meldungen aus dem schweizweiten
/// Störungsdienst, schon den Favoriten zugeordnet.
List<AffectedDisruption> collectDisruptions(
  List<(Favorite, DepartureBoard)> boards,
  DateTime now, {
  List<(Favorite, Disruption)> network = const [],
}) {
  final byId = <String, (Disruption, List<Favorite>)>{};
  final lineModes = <String, TransitMode>{};
  for (final (favorite, board) in boards) {
    for (final d in board.departures) {
      lineModes.putIfAbsent(d.line, () => d.mode);
    }
    for (final d in board.upcoming(now).disruptions) {
      final entry = byId.putIfAbsent(d.id, () => (d, []));
      if (!entry.$2.any((f) => f.id == favorite.id)) entry.$2.add(favorite);
    }
  }
  final utc = now.toUtc();
  for (final (favorite, d) in network) {
    if (d.isOverAt(utc)) continue;
    // Gleiche Nummer wie aus der Tafel: die Tafel-Meldung bleibt.
    final entry = byId.putIfAbsent(d.id, () => (d, []));
    if (!entry.$2.any((f) => f.id == favorite.id)) entry.$2.add(favorite);
  }
  return [
    for (final (d, favorites) in byId.values)
      AffectedDisruption(
        disruption: d,
        favorites: favorites,
        lineModes: {for (final line in d.lines) line: ?lineModes[line]},
      ),
  ]..sort((a, b) => compareDisruptions(a.disruption, b.disruption, utc));
}

/// Störungen der Favoriten. `complete` ist nur wahr, wenn alle Tafeln frisch
/// geladen wurden (kein Fehler, kein Offline-Stand, alle Favoriten) – nur
/// dann darf Övi eine fehlende Meldung als „behoben“ deuten.
typedef FavoriteDisruptions = ({List<AffectedDisruption> items, bool complete});
