import 'package:oevi/features/departures/domain/departure.dart';

/// Wie die Abfahrtszeit angezeigt wird.
sealed class DepartureTime {
  const new();
}

/// Fährt jetzt (innerhalb einer halben Minute).
final class DepartsNow extends DepartureTime {
  const new();
}

/// Countdown in Minuten (1–59).
final class DepartsIn extends DepartureTime {
  const new(this.minutes);
  final int minutes;
}

/// Uhrzeit (ab einer Stunde).
final class DepartsAt extends DepartureTime {
  const new(this.time);

  /// Lokale Zeit.
  final DateTime time;
}

/// Anzeigeform der Abfahrt [d] bei [now]: „jetzt“, „in 3′“ oder „14:05“.
DepartureTime departureTime(Departure d, DateTime now) {
  final seconds = d.effectiveTime.difference(now).inSeconds;
  if (seconds <= 30) return const DepartsNow();
  final minutes = (seconds / 60).round();
  if (minutes < 60) return DepartsIn(minutes < 1 ? 1 : minutes);
  return DepartsAt(d.effectiveTime.toLocal());
}
