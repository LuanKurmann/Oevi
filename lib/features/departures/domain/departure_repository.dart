import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';

/// Quelle für Abfahrten (Fahrplan-API oder Demo-Daten).
abstract interface class DepartureSource {
  /// Nächste Abfahrten an [stopId] ab jetzt.
  Future<Result<List<Departure>>> departures(String stopId);
}

/// Offline-Speicher für die letzten bekannten Tafeln.
abstract interface class DepartureCache {
  DepartureBoard? read(String stopId);
  Future<void> write(DepartureBoard board);
}
