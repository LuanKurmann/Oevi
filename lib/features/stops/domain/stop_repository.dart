import 'package:oevi/core/result.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';

/// Suche nach Haltestellen (Fahrplan-API oder Demo-Daten).
abstract interface class StopSearch {
  /// Haltestellen, deren Name zu [query] passt. Leere Eingabe → `[]`.
  Future<Result<List<Stop>>> searchStops(String query);

  /// Haltestellen im Umkreis von [radiusMeters] um [position].
  ///
  /// Datenschutz: Wer die Position weitergibt, rundet sie vorher auf rund
  /// 100 m (siehe `OjpClient.stopsNear`).
  Future<Result<List<Stop>>> stopsNear(
    GeoPoint position, {
    int radiusMeters = 1000,
  });
}

/// Zuletzt gesuchte Haltestellen (nur lokal auf dem Gerät).
abstract interface class RecentStopsRepository {
  List<Stop> load();
  Future<void> save(List<Stop> stops);
}
