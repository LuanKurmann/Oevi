/// Basisklasse aller Fehler des OJP-Clients.
sealed class OjpException implements Exception {
  const new(this.message);

  /// Technische Beschreibung (nicht für die Anzeige gedacht).
  final String message;

  @override
  String toString() => 'OjpException($message)';
}

/// Netzwerkfehler oder Zeitüberschreitung. Erneuter Versuch sinnvoll.
final class OjpNetworkException extends OjpException {
  /// Erstellt den Fehler.
  const new(super.message);
}

/// API-Key fehlt, ist ungültig oder gesperrt (HTTP 401/403).
final class OjpAuthException extends OjpException {
  /// Erstellt den Fehler.
  const new(super.message);
}

/// Kontingent überschritten (HTTP 429).
final class OjpRateLimitException extends OjpException {
  /// Erstellt den Fehler.
  const new(super.message, {this.retryAfter});

  /// Empfohlene Wartezeit laut `Retry-After`, falls angegeben.
  final Duration? retryAfter;
}

/// Sonstiger HTTP-Fehler (z. B. 404, 5xx).
final class OjpHttpException extends OjpException {
  /// Erstellt den Fehler.
  const new(super.message, {required this.statusCode});

  /// HTTP-Statuscode.
  final int statusCode;

  /// Serverseitiger Fehler (5xx). Erneuter Versuch sinnvoll.
  bool get isServerError => statusCode >= 500;
}

/// Antwort ist kein gültiges OJP-XML.
final class OjpParseException extends OjpException {
  /// Erstellt den Fehler.
  const new(super.message);
}

/// Der OJP-Dienst meldet einen fachlichen Fehler (`siri:ErrorCondition`).
final class OjpServiceException extends OjpException {
  /// Erstellt den Fehler.
  const new(super.message);
}
