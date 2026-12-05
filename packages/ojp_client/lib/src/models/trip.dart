import 'package:meta/meta.dart';
import 'package:ojp_client/src/models/geo_position.dart';
import 'package:ojp_client/src/models/situation.dart';
import 'package:ojp_client/src/models/transport_mode.dart';

/// Start oder Ziel einer Verbindungssuche: eine Haltestelle oder eine
/// Position (z. B. „Mein Standort“).
@immutable
final class TripPlace {
  /// Haltestelle mit ihrer Referenz aus der Haltestellensuche.
  const new stop(String this.stopRef, {required this.name}) : position = null;

  /// Beliebige Position. Der `OjpClient` rundet sie vor dem Senden.
  const new at(GeoPosition this.position, {required this.name})
    : stopRef = null;

  /// Referenz der Haltestelle (`StopPlaceRef`), sonst `null`.
  final String? stopRef;

  /// Position, falls keine Haltestelle.
  final GeoPosition? position;

  /// Anzeigename.
  final String name;
}

/// Halt am Anfang oder Ende einer Fahrt.
@immutable
final class TripStop {
  /// Erstellt einen Halt.
  const new({
    required this.name,
    this.stopRef,
    this.timetabledTime,
    this.estimatedTime,
    this.plannedQuay,
    this.estimatedQuay,
    this.notServiced = false,
  });

  /// Name der Haltestelle.
  final String name;

  /// Referenz der Haltestelle bzw. Kante.
  final String? stopRef;

  /// Geplante Zeit (UTC): Abfahrt beim Einsteigen, Ankunft beim Aussteigen.
  final DateTime? timetabledTime;

  /// Prognostizierte Zeit (UTC).
  final DateTime? estimatedTime;

  /// Geplantes Gleis bzw. geplante Kante.
  final String? plannedQuay;

  /// Prognostiziertes Gleis bzw. prognostizierte Kante.
  final String? estimatedQuay;

  /// Die Fahrt hält hier nicht.
  final bool notServiced;

  /// Massgebliche Zeit: Prognose, sonst Fahrplan.
  DateTime? get effectiveTime => estimatedTime ?? timetabledTime;

  /// Verspätung, falls Echtzeitdaten vorliegen.
  Duration? get delay => estimatedTime == null || timetabledTime == null
      ? null
      : estimatedTime!.difference(timetabledTime!);

  /// Massgebliches Gleis: Prognose, sonst Fahrplan.
  String? get effectiveQuay => estimatedQuay ?? plannedQuay;

  /// Gleis bzw. Kante hat sich geändert.
  bool get isQuayChange =>
      estimatedQuay != null &&
      plannedQuay != null &&
      estimatedQuay != plannedQuay;
}

/// Teilstück einer Verbindung.
@immutable
sealed class TripLeg {
  const new();

  /// Start des Teilstücks.
  TripStop get from;

  /// Ende des Teilstücks.
  TripStop get to;

  /// Dauer des Teilstücks.
  Duration get duration;
}

/// Fahrt mit einem Verkehrsmittel.
final class RideLeg extends TripLeg {
  /// Erstellt eine Fahrt.
  const new({
    required this.from,
    required this.to,
    required this.lineName,
    required this.mode,
    required this.destination,
    this.journeyRef,
    this.lineRef,
    this.direction,
    this.cancelled = false,
    this.situationRefs = const [],
  });

  @override
  final TripStop from;

  @override
  final TripStop to;

  /// Anzeigename der Linie (z. B. `IC 1`, `17`).
  final String lineName;

  /// Verkehrsmittel.
  final TransportMode mode;

  /// Ziel der Fahrt (Richtung).
  final String destination;

  /// Referenz der Fahrt.
  final String? journeyRef;

  /// Linienreferenz.
  final String? lineRef;

  /// Richtung (`H`/`R`), wie bei Abfahrten.
  final String? direction;

  /// Fällt aus.
  final bool cancelled;

  /// Nummern der zugehörigen Störungsmeldungen.
  final List<String> situationRefs;

  @override
  Duration get duration {
    final a = from.effectiveTime;
    final b = to.effectiveTime;
    return a == null || b == null ? Duration.zero : b.difference(a);
  }
}

/// Fussweg (Umsteigen oder zum Start bzw. vom Ziel).
final class WalkLeg extends TripLeg {
  /// Erstellt einen Fussweg.
  const new({required this.from, required this.to, required this.duration});

  @override
  final TripStop from;

  @override
  final TripStop to;

  @override
  final Duration duration;
}

/// Eine gefundene Verbindung.
@immutable
final class Trip {
  /// Erstellt eine Verbindung.
  const new({required this.id, required this.legs});

  /// Kennung innerhalb der Antwort.
  final String id;

  /// Teilstücke in Reihenfolge.
  final List<TripLeg> legs;

  /// Fahrten mit Verkehrsmitteln.
  Iterable<RideLeg> get rides => legs.whereType<RideLeg>();

  /// Anzahl Umstiege.
  int get transfers => rides.isEmpty ? 0 : rides.length - 1;

  /// Geplante Abfahrt (erste Fahrt, Fusswege davor eingerechnet).
  DateTime get departure => _edge(first: true, planned: true);

  /// Geplante Ankunft (letzte Fahrt, Fusswege danach eingerechnet).
  DateTime get arrival => _edge(first: false, planned: true);

  /// Massgebliche Abfahrt (mit Prognose).
  DateTime get effectiveDeparture => _edge(first: true, planned: false);

  /// Massgebliche Ankunft (mit Prognose).
  DateTime get effectiveArrival => _edge(first: false, planned: false);

  /// Gesamtdauer (massgeblich).
  Duration get duration => effectiveArrival.difference(effectiveDeparture);

  /// Eine Fahrt fällt aus oder ein Halt wird nicht bedient.
  bool get hasCancellation =>
      rides.any((r) => r.cancelled || r.from.notServiced || r.to.notServiced);

  /// Alle Störungsnummern der Verbindung.
  Set<String> get situationRefs => {for (final r in rides) ...r.situationRefs};

  DateTime _edge({required bool first, required bool planned}) {
    final list = first ? legs : legs.reversed.toList();
    var walk = Duration.zero;
    for (final leg in list) {
      if (leg is RideLeg) {
        final stop = first ? leg.from : leg.to;
        final t = planned ? stop.timetabledTime : stop.effectiveTime;
        if (t != null) return first ? t.subtract(walk) : t.add(walk);
      } else {
        walk += leg.duration;
      }
    }
    // Nur Fusswege (sehr kurze Strecke): erste bzw. letzte bekannte Zeit.
    for (final leg in list) {
      final stops = first ? [leg.from, leg.to] : [leg.to, leg.from];
      for (final s in stops) {
        if (s.timetabledTime case final t?) return t;
      }
    }
    return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }
}

/// Ergebnis einer Verbindungssuche.
@immutable
final class TripResults {
  /// Erstellt das Ergebnis.
  const new({required this.trips, this.situations = const []});

  /// Verbindungen, nach Abfahrt sortiert.
  final List<Trip> trips;

  /// Störungsmeldungen zu den Verbindungen.
  final List<Situation> situations;
}
