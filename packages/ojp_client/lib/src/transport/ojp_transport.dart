import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:ojp_client/src/models/ojp_exception.dart';

/// Überträgt eine OJP-Anfrage und liefert den Antwort-Body.
///
/// Austauschbar: direkt zu opentransportdata.swiss ([HttpOjpTransport]) oder
/// später über einen eigenen Proxy, ohne dass sich der Rest der App ändert.
abstract interface class OjpTransport {
  /// Sendet [requestXml] und liefert die XML-Antwort.
  ///
  /// Wirft eine `OjpException` bei Netzwerk- oder HTTP-Fehlern.
  Future<String> send(String requestXml);
}

/// OJP-2.0-Endpunkt von opentransportdata.swiss.
final Uri defaultOjpEndpoint = Uri.parse(
  'https://api.opentransportdata.swiss/ojp20',
);

/// HTTP-Transport mit Bearer-Token.
class HttpOjpTransport implements OjpTransport {
  /// Erstellt den Transport.
  ///
  /// Ist [apiKey] leer (z. B. hinter einem eigenen Proxy), wird kein
  /// `Authorization`-Header gesendet. [userAgent] enthält bewusst keine
  /// personenbezogenen Daten.
  new({
    required this.apiKey,
    Uri? endpoint,
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
    this.userAgent = 'Oevi-App',
  }) : endpoint = endpoint ?? defaultOjpEndpoint,
       _client = client ?? http.Client();

  /// API-Key (wird nie geloggt).
  final String apiKey;

  /// Ziel-URL.
  final Uri endpoint;

  /// Maximale Dauer einer Anfrage.
  final Duration timeout;

  /// User-Agent-Kennung.
  final String userAgent;

  final http.Client _client;

  @override
  Future<String> send(String requestXml) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            endpoint,
            headers: {
              'Content-Type': 'application/xml; charset=utf-8',
              'Accept': 'application/xml',
              'User-Agent': userAgent,
              if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
            },
            body: utf8.encode(requestXml),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw OjpNetworkException(
        'Zeitüberschreitung nach ${timeout.inSeconds} s',
      );
    } on http.ClientException catch (e) {
      throw OjpNetworkException('Verbindungsfehler: ${e.message}');
    }

    final code = response.statusCode;
    if (code >= 200 && code < 300) {
      // Immer als UTF-8 lesen, auch wenn der Server keinen Zeichensatz angibt
      // (sonst würden Umlaute wie in „Zürich“ falsch dekodiert).
      return utf8.decode(response.bodyBytes, allowMalformed: true);
    }
    if (code == 401 || code == 403) {
      throw OjpAuthException('API-Zugriff verweigert (HTTP $code)');
    }
    if (code == 429) {
      throw OjpRateLimitException(
        'Kontingent überschritten (HTTP 429)',
        retryAfter: parseRetryAfter(response.headers['retry-after']),
      );
    }
    throw OjpHttpException('HTTP-Fehler $code', statusCode: code);
  }

  /// Schliesst den zugrundeliegenden HTTP-Client.
  void close() => _client.close();
}

/// Liest einen `Retry-After`-Header in Sekunden. Ungültig → `null`.
Duration? parseRetryAfter(String? value) {
  final seconds = int.tryParse(value?.trim() ?? '');
  if (seconds == null || seconds < 0) return null;
  return Duration(seconds: seconds);
}
