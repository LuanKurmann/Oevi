import 'package:meta/meta.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';

/// Abfahrten einer Haltestelle zu einem Zeitpunkt.
@immutable
final class DepartureBoard {
  const new({
    required this.stopId,
    required this.departures,
    required this.fetchedAt,
    this.staleBecause,
    this.disruptions = const [],
  });

  /// Liest eine gespeicherte Tafel. Wirft [FormatException] bei
  /// unbrauchbaren Daten.
  factory fromJson(Map<String, Object?> json) {
    final stopId = json['stop'];
    final fetchedAt = DateTime.tryParse(json['at'] as String? ?? '');
    final list = json['departures'];
    final disruptions = json['disruptions'];
    if (stopId is! String || fetchedAt == null || list is! List) {
      throw const FormatException('Tafel unvollständig');
    }
    return DepartureBoard(
      stopId: stopId,
      fetchedAt: fetchedAt,
      departures: [
        for (final d in list) Departure.fromJson(d as Map<String, Object?>),
      ],
      disruptions: [
        if (disruptions is List)
          for (final d in disruptions)
            Disruption.fromJson(d as Map<String, Object?>),
      ],
    );
  }

  final String stopId;
  final List<Departure> departures;

  /// Störungsmeldungen an dieser Haltestelle (laufende zuerst).
  final List<Disruption> disruptions;

  /// Zeitpunkt der Abfrage (UTC).
  final DateTime fetchedAt;

  /// Gesetzt, wenn die Daten aus dem Offline-Speicher stammen, weil die
  /// Abfrage fehlschlug.
  final Failure? staleBecause;

  bool get isStale => staleBecause != null;

  /// Gleiche Tafel als veralteter Stand.
  DepartureBoard asStale(Failure failure) => DepartureBoard(
    stopId: stopId,
    departures: departures,
    fetchedAt: fetchedAt,
    staleBecause: failure,
    disruptions: disruptions,
  );

  /// Nur Abfahrten, die bei [now] noch nicht weg sind, und Störungen, die
  /// noch nicht vorbei sind.
  DepartureBoard upcoming(DateTime now) => DepartureBoard(
    stopId: stopId,
    departures: [
      for (final d in departures)
        if (!d.hasLeft(now)) d,
    ],
    fetchedAt: fetchedAt,
    staleBecause: staleBecause,
    disruptions: [
      for (final d in disruptions)
        if (!d.isOverAt(now)) d,
    ],
  );

  /// Meldung mit [id], falls bekannt.
  Disruption? disruption(String id) =>
      disruptions.where((d) => d.id == id).firstOrNull;

  Map<String, Object?> toJson() => {
    'stop': stopId,
    'at': fetchedAt.toUtc().toIso8601String(),
    'departures': [for (final d in departures) d.toJson()],
    if (disruptions.isNotEmpty)
      'disruptions': [for (final d in disruptions) d.toJson()],
  };

  @override
  bool operator ==(Object other) =>
      other is DepartureBoard &&
      other.stopId == stopId &&
      other.fetchedAt == fetchedAt &&
      other.staleBecause == staleBecause &&
      _sameList(other.departures, departures) &&
      _sameList(other.disruptions, disruptions);

  @override
  int get hashCode =>
      Object.hash(stopId, fetchedAt, staleBecause, Object.hashAll(departures));
}

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
