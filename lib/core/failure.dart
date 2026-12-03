/// Fachliche Fehlerarten, wie die Oberfläche sie unterscheidet.
///
/// Bewusst ohne technische Details (keine URLs, Keys oder Rohdaten), damit
/// nichts davon in Logs oder auf dem Bildschirm landet.
enum Failure {
  /// Kein Netz oder Zeitüberschreitung → Offline-Illustration, später erneut.
  offline,

  /// Kontingent überschritten → kurz warten.
  rateLimited,

  /// Zugriff verweigert (API-Key) → Hinweis, App-Update nötig.
  unauthorized,

  /// Dienst gestört (5xx) → später erneut.
  serviceUnavailable,

  /// Antwort unbrauchbar oder fachlicher Fehler der API.
  invalidData,

  /// Unerwarteter Fehler.
  unknown;

  /// Lohnt sich ein automatischer erneuter Versuch?
  bool get isRetryable => switch (this) {
    offline || rateLimited || serviceUnavailable => true,
    unauthorized || invalidData || unknown => false,
  };
}
