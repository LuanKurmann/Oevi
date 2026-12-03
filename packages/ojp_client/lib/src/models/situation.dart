import 'package:meta/meta.dart';
import 'package:ojp_client/src/models/departure.dart';

/// Zeitraum einer Störungsmeldung (UTC). [end] `null` = offen.
@immutable
final class SituationPeriod {
  /// Erstellt einen Zeitraum.
  const new(this.start, [this.end]);

  /// Beginn.
  final DateTime start;

  /// Ende, `null` = offen.
  final DateTime? end;

  /// Liegt [time] im Zeitraum?
  bool contains(DateTime time) =>
      !time.isBefore(start) && (end == null || time.isBefore(end!));

  @override
  bool operator ==(Object other) =>
      other is SituationPeriod && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'SituationPeriod($start – $end)';
}

/// Eine Störungsmeldung (SIRI-SX `PtSituation`), wie sie OJP bei den
/// Abfahrten mitliefert.
@immutable
final class Situation {
  /// Erstellt eine Meldung.
  const new({
    required this.id,
    this.version,
    this.cause,
    this.severity,
    this.priority,
    this.planned = false,
    this.validity = const [],
    this.publication,
    this.summary,
    this.reason,
    this.description,
    this.consequence,
    this.recommendation,
    this.duration,
    this.affectedLines = const [],
    this.affectedStops = const [],
  });

  /// `SituationNumber`.
  final String id;

  /// Version; höhere Versionen ersetzen ältere.
  final int? version;

  /// SIRI-`AlertCause` (z. B. `constructionWork`), oft `undefinedAlertCause`.
  final String? cause;

  /// SIRI-`Severity` (z. B. `normal`, `severe`).
  final String? severity;

  /// 1 = höchste Priorität.
  final int? priority;

  /// Geplant (z. B. Bauarbeiten) statt unvorhergesehen.
  final bool planned;

  /// Wann die Einschränkung gilt.
  final List<SituationPeriod> validity;

  /// Wann die Meldung gezeigt werden soll.
  final SituationPeriod? publication;

  /// Kurztext (in der angefragten Sprache, falls vorhanden).
  final String? summary;

  /// Grund.
  final String? reason;

  /// Beschreibung (z. B. betroffene Linien).
  final String? description;

  /// Folgen für Reisende.
  final String? consequence;

  /// Empfehlung für Reisende.
  final String? recommendation;

  /// Dauer als Text („Die Einschränkung dauert von … bis …“).
  final String? duration;

  /// Betroffene Linien (`PublishedLineName`).
  final List<String> affectedLines;

  /// Namen der betroffenen Haltestellen.
  final List<String> affectedStops;

  /// Hat einen Text für Reisende? Meldungen ohne Text zeigt Övi nicht.
  bool get hasText => summary != null;

  /// Gilt die Einschränkung gerade?
  bool isActiveAt(DateTime time) =>
      validity.isEmpty || validity.any((p) => p.contains(time));

  /// Soll die Meldung zu [time] gezeigt werden? Text vorhanden, im
  /// Publikationsfenster und nicht vollständig vorbei.
  bool isRelevantAt(DateTime time) =>
      hasText &&
      (publication?.contains(time) ?? true) &&
      (validity.isEmpty ||
          validity.any((p) => p.end == null || p.end!.isAfter(time)));

  /// Nächster Beginn nach [time], falls die Einschränkung noch nicht gilt.
  DateTime? nextStartAfter(DateTime time) {
    if (isActiveAt(time)) return null;
    final starts = [
      for (final p in validity)
        if (p.start.isAfter(time)) p.start,
    ]..sort();
    return starts.firstOrNull;
  }

  /// Ende der laufenden bzw. nächsten Einschränkung.
  DateTime? endAfter(DateTime time) {
    for (final p in [...validity]..sort((a, b) => a.start.compareTo(b.start))) {
      if (p.end == null || p.end!.isAfter(time)) return p.end;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is Situation && other.id == id && other.version == version;

  @override
  int get hashCode => Object.hash(id, version);

  @override
  String toString() => 'Situation($id v$version, $summary)';
}

/// Abfahrten und die dazugehörigen Störungsmeldungen einer Haltestelle.
@immutable
final class StopEvents {
  /// Erstellt das Ergebnis.
  const new({required this.departures, this.situations = const []});

  /// Nach Abfahrtszeit sortiert.
  final List<Departure> departures;

  /// Störungsmeldungen aus dem Antwort-Kontext.
  final List<Situation> situations;
}
