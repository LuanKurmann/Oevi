import 'package:meta/meta.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/routines/domain/routine.dart';

/// Was Övi melden würde.
enum RoutineAlertKind { delay, cancelled, quayChange, disruption }

/// Eine Meldung zu einer Routine.
@immutable
final class RoutineAlert {
  const new({
    required this.kind,
    required this.key,
    this.departure,
    this.disruption,
  });

  final RoutineAlertKind kind;

  /// Eindeutig je Fahrt, Art und Wert – dieselbe Meldung kommt nur einmal
  /// (Konzept §5.7: „Bereits gemeldet?“).
  final String key;

  final Departure? departure;
  final Disruption? disruption;

  @override
  bool operator ==(Object other) =>
      other is RoutineAlert && other.kind == kind && other.key == key;

  @override
  int get hashCode => Object.hash(kind, key);

  @override
  String toString() => 'RoutineAlert($kind, $key)';
}

/// Ampel für die Statuskarte (Konzept §3.1 E „Pendeln“).
enum RoutineLight { green, yellow, red, unknown }

/// Zustand einer Routine für die Anzeige.
@immutable
final class RoutineStatus {
  const new({required this.light, required this.departures, this.next});

  final RoutineLight light;

  /// Passende Abfahrten im (bzw. ab jetzt bis zum Ende des) Zeitfensters.
  final List<Departure> departures;

  /// Nächste fahrende Abfahrt (nicht ausgefallen).
  final Departure? next;
}

/// Abfahrten der Routine: Filter, noch nicht weg, geplant bis zum Ende des
/// Zeitfensters (am Tag von [now]).
List<Departure> routineDepartures(
  Routine routine,
  DepartureBoard board,
  DateTime now,
) {
  final local = now.toLocal();
  final end = routine.windowOn(local).end;
  return [
    for (final d in routine.filter.apply(board.upcoming(now).departures))
      if (d.plannedTime.toLocal().isBefore(end)) d,
  ];
}

/// Ampel und nächste Abfahrt.
RoutineStatus routineStatus(
  Routine routine,
  DepartureBoard board,
  DateTime now,
) {
  final list = routineDepartures(routine, board, now);
  final next = list.where((d) => !d.cancelled).firstOrNull;
  final alerts = checkRoutine(routine, board, now);
  final light = switch (alerts) {
    _ when list.isEmpty => RoutineLight.unknown,
    _
        when next == null ||
            alerts.any(
              (a) =>
                  a.kind == RoutineAlertKind.cancelled ||
                  (a.kind == RoutineAlertKind.disruption &&
                      a.disruption!.severe),
            ) =>
      RoutineLight.red,
    [_, ...] => RoutineLight.yellow,
    _ => RoutineLight.green,
  };
  return RoutineStatus(light: light, departures: list, next: next);
}

/// Prüft eine Routine (Konzept §5.7) und liefert die Meldungen, die noch
/// nicht in [alreadySent] stehen. Reine Funktion, ohne Plattform.
///
/// Gemeldet wird: Verspätung ab [Routine.delayThreshold] Minuten (erneut,
/// wenn sie um eine weitere Schwelle wächst), Ausfall, Gleis- bzw.
/// Kantenwechsel und Störungsmeldungen zu den passenden Fahrten, die gerade
/// gelten.
List<RoutineAlert> checkRoutine(
  Routine routine,
  DepartureBoard board,
  DateTime now, {
  Set<String> alreadySent = const {},
}) {
  final alerts = <RoutineAlert>[];
  final departures = routineDepartures(routine, board, now);
  for (final d in departures) {
    if (d.cancelled) {
      alerts.add(
        RoutineAlert(
          kind: RoutineAlertKind.cancelled,
          key: '${d.id}|cancelled',
          departure: d,
        ),
      );
      continue;
    }
    final step = routine.delayThreshold;
    if (d.delayMinutes >= step) {
      alerts.add(
        RoutineAlert(
          kind: RoutineAlertKind.delay,
          key: '${d.id}|delay|${d.delayMinutes ~/ step}',
          departure: d,
        ),
      );
    }
    if (d.quayChanged) {
      alerts.add(
        RoutineAlert(
          kind: RoutineAlertKind.quayChange,
          key: '${d.id}|quay|${d.estimatedQuay}',
          departure: d,
        ),
      );
    }
  }
  final referenced = {for (final d in departures) ...d.disruptionIds};
  for (final id in referenced.toList()..sort()) {
    final disruption = board.disruption(id);
    if (disruption == null || !disruption.isActiveAt(now.toUtc())) continue;
    alerts.add(
      RoutineAlert(
        kind: RoutineAlertKind.disruption,
        key: 'disruption|$id',
        disruption: disruption,
        departure: departures.firstWhere((d) => d.disruptionIds.contains(id)),
      ),
    );
  }
  return [
    for (final a in alerts)
      if (!alreadySent.contains('${routine.id}|${a.key}')) a,
  ];
}

/// Schlüssel einer gesendeten Meldung im Speicher (Routine + Meldung).
String sentKey(Routine routine, RoutineAlert alert) =>
    '${routine.id}|${alert.key}';
