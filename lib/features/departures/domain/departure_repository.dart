import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';

/// Abfahrten einer Haltestelle samt Störungsmeldungen.
typedef StopDepartures = ({
  List<Departure> departures,
  List<Disruption> disruptions,
});

/// Quelle für Abfahrten (Fahrplan-API oder Demo-Daten).
abstract interface class DepartureSource {
  /// Nächste Abfahrten an [stopId] ab jetzt, mit den Störungsmeldungen,
  /// die die Haltestelle betreffen.
  Future<Result<StopDepartures>> departures(String stopId);
}

/// Offline-Speicher für die letzten bekannten Tafeln.
abstract interface class DepartureCache {
  DepartureBoard? read(String stopId);
  Future<void> write(DepartureBoard board);
}
