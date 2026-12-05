import 'package:meta/meta.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/quay.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';

/// Start oder Ziel einer Verbindung: eine Haltestelle oder der eigene
/// Standort (wird erst beim Suchen ermittelt und nie gespeichert).
@immutable
sealed class JourneyPlace {
  const new();
}

/// Eine Haltestelle.
final class JourneyStopPlace extends JourneyPlace {
  const new(this.stop);

  final Stop stop;

  @override
  bool operator ==(Object other) =>
      other is JourneyStopPlace && other.stop.id == stop.id;

  @override
  int get hashCode => stop.id.hashCode;
}

/// „Mein Standort“.
final class HerePlace extends JourneyPlace {
  const new();

  @override
  bool operator ==(Object other) => other is HerePlace;

  @override
  int get hashCode => 0;
}

/// Wann die Verbindung fahren soll.
@immutable
final class JourneyTime {
  /// Ab jetzt.
  const new now() : at = null, arriveBy = false;

  /// Abfahrt ab [at].
  const new departAt(DateTime this.at) : arriveBy = false;

  /// Ankunft bis [at].
  const new arriveAt(DateTime this.at) : arriveBy = true;

  /// `null` = jetzt.
  final DateTime? at;
  final bool arriveBy;

  bool get isNow => at == null;

  @override
  bool operator ==(Object other) =>
      other is JourneyTime && other.at == at && other.arriveBy == arriveBy;

  @override
  int get hashCode => Object.hash(at, arriveBy);
}

/// Eine Suchanfrage.
@immutable
final class JourneyQuery {
  const new({required this.from, required this.to, this.time = const .now()});

  final JourneyPlace from;
  final JourneyPlace to;
  final JourneyTime time;

  /// Start und Ziel sind dieselbe Haltestelle.
  bool get isSamePlace => from == to;

  @override
  bool operator ==(Object other) =>
      other is JourneyQuery &&
      other.from == from &&
      other.to == to &&
      other.time == time;

  @override
  int get hashCode => Object.hash(from, to, time);
}

/// Halt am Anfang oder Ende eines Teilstücks.
@immutable
final class JourneyStop {
  const new({
    required this.name,
    this.stopId,
    this.plannedTime,
    this.estimatedTime,
    this.plannedQuay,
    this.estimatedQuay,
    this.notServiced = false,
  });

  final String name;

  /// Kennung der Haltestelle (ohne Kante), falls bekannt.
  final String? stopId;
  final DateTime? plannedTime;
  final DateTime? estimatedTime;
  final String? plannedQuay;
  final String? estimatedQuay;
  final bool notServiced;

  DateTime? get time => estimatedTime ?? plannedTime;

  /// Verspätung in ganzen Minuten (abgerundet), `null` ohne Echtzeit.
  int? get delayMinutes => estimatedTime == null || plannedTime == null
      ? null
      : estimatedTime!.difference(plannedTime!).inMinutes;

  String? get quay => estimatedQuay ?? plannedQuay;

  bool get quayChanged =>
      plannedQuay != null &&
      estimatedQuay != null &&
      isQuayChange(plannedQuay!, estimatedQuay!);
}

/// Teilstück einer Verbindung.
@immutable
sealed class JourneyLeg {
  const new();

  JourneyStop get from;
  JourneyStop get to;
  Duration get duration;
}

/// Fahrt mit einem Verkehrsmittel.
final class RideLeg extends JourneyLeg {
  const new({
    required this.from,
    required this.to,
    required this.line,
    required this.mode,
    required this.destination,
    this.direction,
    this.cancelled = false,
    this.disruptionIds = const [],
  });

  @override
  final JourneyStop from;

  @override
  final JourneyStop to;
  final String line;
  final TransitMode mode;
  final String destination;

  /// Richtung (`H`/`R`) wie bei den Abfahrten.
  final String? direction;
  final bool cancelled;
  final List<String> disruptionIds;

  /// Wie `Departure.directionKey` (für den Richtungsfilter einer Routine).
  String get directionKey => '$line|${direction ?? '>$destination'}';

  /// Fällt aus oder hält nicht.
  bool get isBroken => cancelled || from.notServiced || to.notServiced;

  @override
  Duration get duration {
    final a = from.time;
    final b = to.time;
    return a == null || b == null ? Duration.zero : b.difference(a);
  }
}

/// Fussweg.
final class WalkLeg extends JourneyLeg {
  const new({required this.from, required this.to, required this.duration});

  @override
  final JourneyStop from;

  @override
  final JourneyStop to;

  @override
  final Duration duration;
}

/// Eine Verbindung.
@immutable
final class Journey {
  const new({
    required this.id,
    required this.legs,
    required this.departure,
    required this.arrival,
    required this.plannedDeparture,
    required this.plannedArrival,
  });

  final String id;
  final List<JourneyLeg> legs;

  /// Massgebliche Abfahrt und Ankunft (mit Prognose).
  final DateTime departure;
  final DateTime arrival;

  /// Laut Fahrplan.
  final DateTime plannedDeparture;
  final DateTime plannedArrival;

  Iterable<RideLeg> get rides => legs.whereType<RideLeg>();

  int get transfers => rides.isEmpty ? 0 : rides.length - 1;

  Duration get duration => arrival.difference(departure);

  /// Abfahrt bzw. Ankunft weicht vom Fahrplan ab (ganze Minuten).
  int get departureDelay => departure.difference(plannedDeparture).inMinutes;
  int get arrivalDelay => arrival.difference(plannedArrival).inMinutes;

  /// Eine Fahrt fällt aus oder ein Halt wird nicht bedient.
  bool get isBroken => rides.any((r) => r.isBroken);

  Set<String> get disruptionIds => {for (final r in rides) ...r.disruptionIds};

  /// Erste Fahrt (für Routinen und die Kurzansicht).
  RideLeg? get firstRide => rides.firstOrNull;

  /// Fussweg vor der ersten Fahrt.
  Duration get walkBefore {
    var total = Duration.zero;
    for (final l in legs) {
      if (l is RideLeg) break;
      total += l.duration;
    }
    return total;
  }
}

/// Gefundene Verbindungen samt Störungsmeldungen.
typedef JourneyResults = ({
  List<Journey> journeys,
  List<Disruption> disruptions,
});

/// Sucht Verbindungen (Fahrplan-API oder Demo-Daten).
abstract interface class JourneyPlanner {
  /// [from] und [to] sind schon aufgelöst: „Mein Standort“ als [GeoPoint].
  Future<Result<JourneyResults>> plan({
    required ResolvedPlace from,
    required ResolvedPlace to,
    required JourneyTime time,
  });
}

/// Start oder Ziel, wie es an die Suche geht.
typedef ResolvedPlace = ({String name, Stop? stop, GeoPoint? position});

/// Kennung der Haltestelle aus einer Kanten-Kennung, z. B.
/// `ch:1:sloid:90014:0:4` → `ch:1:sloid:90014`. Andere bleiben, wie sie sind.
String stopIdOf(String quayId) {
  final parts = quayId.split(':');
  if (parts.length > 4 && parts[2] == 'sloid') {
    return parts.take(4).join(':');
  }
  return quayId;
}
