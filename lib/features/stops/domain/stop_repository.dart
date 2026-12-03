import 'package:oevi/core/result.dart';
import 'package:oevi/features/stops/domain/stop.dart';

/// Suche nach Haltestellen (Fahrplan-API oder Demo-Daten).
abstract interface class StopSearch {
  /// Haltestellen, deren Name zu [query] passt. Leere Eingabe → `[]`.
  Future<Result<List<Stop>>> searchStops(String query);
}

/// Zuletzt gesuchte Haltestellen (nur lokal auf dem Gerät).
abstract interface class RecentStopsRepository {
  List<Stop> load();
  Future<void> save(List<Stop> stops);
}
