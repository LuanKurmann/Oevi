/// Schnittstellen der Routinen zur Plattform (Benachrichtigungen,
/// Hintergrundplanung, Speicher). Umsetzungen in `data/`.
library;

/// Zeigt eine lokale Benachrichtigung (in Tests austauschbar).
abstract interface class RoutineNotifications {
  /// Fragt die Erlaubnis an (Android 13+, iOS). `true` = erlaubt.
  Future<bool> requestPermission();

  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  });
}

/// Plant die nächste Hintergrundprüfung (in Tests austauschbar).
abstract interface class RoutineScheduler {
  /// Nächste Prüfung nach [delay]; `null` = keine mehr nötig.
  Future<void> scheduleNext(Duration? delay);
}

/// Merkt sich gesendete Meldungen.
abstract interface class SentAlerts {
  Set<String> load(DateTime now);
  Future<void> add(Iterable<String> keys, DateTime now);
}

/// Angetippte Benachrichtigungen (Nutzlast = Haltestellen-Kennung).
abstract interface class NotificationTaps {
  /// Antippen, während die App läuft.
  Stream<String> get taps;

  /// Haltestelle, falls die App über eine Benachrichtigung gestartet wurde.
  Future<String?> launchStopId();
}
