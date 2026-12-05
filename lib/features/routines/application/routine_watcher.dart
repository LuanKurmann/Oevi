import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/routines/domain/quiet_hours.dart';
import 'package:oevi/features/routines/domain/routine.dart';
import 'package:oevi/features/routines/domain/routine_check.dart';
import 'package:oevi/features/routines/domain/routine_ports.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Abstand der Prüfungen, während Övi auf eine Routine schaut.
const Duration routineCheckInterval = Duration(minutes: 5);

/// Wann soll Övi das nächste Mal prüfen? Während einer beobachteten
/// Routine alle [routineCheckInterval], sonst zum nächsten Beginn (30 min
/// vor einem Zeitfenster). `null`, wenn keine Routine Benachrichtigungen
/// will. [now] ist Ortszeit.
Duration? nextCheckDelay(List<Routine> routines, DateTime now) {
  final relevant = [
    for (final r in routines)
      if (r.notify) r,
  ];
  if (relevant.any((r) => r.isWatchedAt(now))) return routineCheckInterval;
  DateTime? next;
  for (final r in relevant) {
    final start = r.nextWatchStart(now);
    if (start != null && (next == null || start.isBefore(next))) next = start;
  }
  return next?.difference(now);
}

/// Text einer Meldung („Bus 17 nach Bern Bahnhof, 07:28: +4′“).
({String title, String body}) alertText(
  AppLocalizations l10n,
  Routine routine,
  RoutineAlert alert,
  String Function(DateTime) clock,
) {
  final d = alert.departure;
  final trip = d == null
      ? routine.title
      : l10n.routineAlertTrip(d.line, d.destination, clock(d.plannedTime));
  final body = switch (alert.kind) {
    RoutineAlertKind.cancelled => l10n.routineAlertCancelled(trip),
    RoutineAlertKind.delay => l10n.routineAlertDelay(trip, d!.delayMinutes),
    RoutineAlertKind.quayChange => l10n.routineAlertQuay(
      trip,
      d!.estimatedQuay ?? '',
    ),
    RoutineAlertKind.disruption => alert.disruption!.title,
  };
  final emoji = routine.emoji;
  return (
    title: emoji == null ? routine.title : '$emoji ${routine.title}',
    body: body,
  );
}

/// Eine Hintergrundprüfung (Konzept §5.7): für jede beobachtete Routine
/// mit Benachrichtigungen die Tafel holen, neue Meldungen zeigen, sich
/// diese merken und die nächste Prüfung planen.
///
/// Fragt die API nur für Routinen ab, die gerade beobachtet werden. In der
/// [quietHours] gibt es keine Benachrichtigungen.
/// Liefert die Zahl der gezeigten Benachrichtigungen.
Future<int> runRoutineCheck({
  required List<Routine> routines,
  required Future<Result<DepartureBoard>> Function(String stopId) loadBoard,
  required SentAlerts sent,
  required RoutineNotifications notifications,
  required RoutineScheduler scheduler,
  required AppLocalizations l10n,
  required DateTime now,
  QuietHours quietHours = const QuietHours(enabled: false),
}) async {
  final local = now.toLocal();
  var shown = 0;
  final alreadySent = sent.load(now);
  for (final routine in routines) {
    if (!routine.notify || !routine.isWatchedAt(local)) continue;
    final result = await loadBoard(routine.stop.id);
    if (result case Ok(:final value)) {
      // Veraltete Daten (offline) nicht als Neuigkeit melden.
      if (value.isStale) continue;
      final alerts = checkRoutine(
        routine,
        value,
        now,
        alreadySent: alreadySent,
      );
      // In der Ruhezeit nichts zeigen, aber als erledigt merken: Was nachts
      // passiert, ist am Morgen keine Neuigkeit mehr.
      final quiet = quietHours.contains(local);
      for (final alert in alerts) {
        if (quiet) continue;
        final text = alertText(l10n, routine, alert, _clock);
        await notifications.show(
          id: sentKey(routine, alert).hashCode & 0x7fffffff,
          title: text.title,
          body: text.body,
          payload: routine.stop.id,
        );
        shown++;
      }
      await sent.add([for (final a in alerts) sentKey(routine, a)], now);
    }
  }
  await scheduler.scheduleNext(nextCheckDelay(routines, local));
  return shown;
}

String _clock(DateTime t) {
  final l = t.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:'
      '${l.minute.toString().padLeft(2, '0')}';
}
