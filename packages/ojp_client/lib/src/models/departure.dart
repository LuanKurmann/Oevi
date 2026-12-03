import 'package:meta/meta.dart';
import 'package:ojp_client/src/models/transport_mode.dart';

/// Eine Abfahrt an einer Haltestelle (OJP `StopEvent`).
@immutable
final class Departure {
  /// Erstellt eine Abfahrt.
  const new({
    required this.journeyRef,
    required this.lineName,
    required this.mode,
    required this.destination,
    required this.timetabledTime,
    this.operatingDayRef,
    this.lineRef,
    this.estimatedTime,
    this.plannedQuay,
    this.estimatedQuay,
    this.cancelled = false,
    this.situationRefs = const [],
  });

  /// Referenz der Fahrt.
  final String journeyRef;

  /// Betriebstag der Fahrt (z. B. `2026-12-03`).
  final String? operatingDayRef;

  /// Anzeigename der Linie (z. B. `IC 1`, `S3`, `9`).
  final String lineName;

  /// Linienreferenz, falls geliefert.
  final String? lineRef;

  /// Verkehrsmittel.
  final TransportMode mode;

  /// Ziel der Fahrt.
  final String destination;

  /// Geplante Abfahrtszeit (UTC).
  final DateTime timetabledTime;

  /// Prognostizierte Abfahrtszeit (UTC), falls Echtzeitdaten vorliegen.
  final DateTime? estimatedTime;

  /// Geplantes Gleis bzw. geplante Kante.
  final String? plannedQuay;

  /// Prognostiziertes Gleis bzw. prognostizierte Kante.
  final String? estimatedQuay;

  /// Fällt aus bzw. hält hier nicht.
  final bool cancelled;

  /// Nummern der zugehörigen Störungsmeldungen (SIRI-SX).
  final List<String> situationRefs;

  /// Eindeutige ID der Fahrt über Betriebstage hinweg.
  String get id => '${operatingDayRef ?? ''}|$journeyRef';

  /// Massgebliche Zeit: Prognose, sonst Fahrplan.
  DateTime get effectiveTime => estimatedTime ?? timetabledTime;

  /// Verspätung. `null`, wenn keine Echtzeitdaten vorliegen.
  /// Negativ bei verfrühter Abfahrt.
  Duration? get delay => estimatedTime?.difference(timetabledTime);

  /// Hat Echtzeitdaten.
  bool get hasRealtime => estimatedTime != null;

  /// Massgebliches Gleis: Prognose, sonst Fahrplan.
  String? get effectiveQuay => estimatedQuay ?? plannedQuay;

  /// Gleis bzw. Kante hat sich geändert.
  bool get quayChanged =>
      estimatedQuay != null &&
      plannedQuay != null &&
      estimatedQuay != plannedQuay;

  @override
  bool operator ==(Object other) =>
      other is Departure &&
      other.journeyRef == journeyRef &&
      other.operatingDayRef == operatingDayRef &&
      other.lineName == lineName &&
      other.lineRef == lineRef &&
      other.mode == mode &&
      other.destination == destination &&
      other.timetabledTime == timetabledTime &&
      other.estimatedTime == estimatedTime &&
      other.plannedQuay == plannedQuay &&
      other.estimatedQuay == estimatedQuay &&
      other.cancelled == cancelled &&
      _listEquals(other.situationRefs, situationRefs);

  @override
  int get hashCode => Object.hash(
    journeyRef,
    operatingDayRef,
    lineName,
    lineRef,
    mode,
    destination,
    timetabledTime,
    estimatedTime,
    plannedQuay,
    estimatedQuay,
    cancelled,
    Object.hashAll(situationRefs),
  );

  @override
  String toString() =>
      'Departure($lineName → $destination, ${timetabledTime.toIso8601String()}'
      '${delay != null ? ', +${delay!.inMinutes}′' : ''}'
      '${cancelled ? ', ausgefallen' : ''})';
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
