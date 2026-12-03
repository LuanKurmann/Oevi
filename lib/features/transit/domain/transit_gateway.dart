import 'package:oevi/features/departures/domain/departure_repository.dart';
import 'package:oevi/features/stops/domain/stop_repository.dart';

/// Zugang zu Fahrplandaten: Haltestellensuche und Abfahrten.
abstract interface class TransitGateway implements StopSearch, DepartureSource;
