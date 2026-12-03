import 'package:meta/meta.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/nearby/domain/nearby_stop.dart';

/// Zustand der Ansicht „In der Nähe“.
@immutable
sealed class NearbyState {
  const new();
}

/// Prüft still, ob die Erlaubnis schon besteht.
final class NearbyChecking extends NearbyState {
  const new();
}

/// Övi erklärt, wozu der Standort gebraucht wird, und wartet auf die
/// Einwilligung.
final class NearbyIntro extends NearbyState {
  const new();
}

/// Standort und Haltestellen werden gesucht.
final class NearbyLocating extends NearbyState {
  const new();
}

/// Haltestellen gefunden (oder keine im grössten Umkreis).
final class NearbyLoaded extends NearbyState {
  const new({
    required this.stops,
    required this.radiusMeters,
    this.approximate = false,
  });

  /// Nach Entfernung sortiert.
  final List<NearbyStop> stops;

  /// Umkreis der letzten Anfrage.
  final int radiusMeters;

  /// Nur ungefährer Standort erlaubt → Entfernungen unsicher.
  final bool approximate;
}

/// Kein Standort.
final class NearbyLocationProblem extends NearbyState {
  const new(this.problem);
  final LocationProblem problem;
}

/// Standort da, aber der Fahrplan antwortet nicht.
final class NearbyFailed extends NearbyState {
  const new(this.failure);
  final Failure failure;
}
