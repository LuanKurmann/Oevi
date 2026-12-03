/// Build-Konfiguration aus `--dart-define` bzw. `--dart-define-from-file`.
///
/// Der API-Key wird nie im Repository gespeichert. Lokal:
/// `flutter run --dart-define-from-file=config/dev.local.json`
/// (Vorlage: `config/example.json`).
class AppConfig {
  const new({required this.ojpApiKey, this.ojpEndpoint});

  /// Liest die Werte aus der Build-Umgebung.
  factory fromEnvironment() {
    const key = String.fromEnvironment('OJP_API_KEY');
    const endpoint = String.fromEnvironment('OJP_ENDPOINT');
    return AppConfig(
      ojpApiKey: key,
      ojpEndpoint: endpoint.isEmpty ? null : Uri.parse(endpoint),
    );
  }

  /// API-Key für opentransportdata.swiss (leer = über Proxy ohne Key).
  final String ojpApiKey;

  /// Abweichender Endpunkt, z. B. ein eigener Proxy. `null` = Standard.
  final Uri? ojpEndpoint;

  /// Ist ein Zugang zur Fahrplan-API konfiguriert?
  bool get hasOjpAccess => ojpApiKey.isNotEmpty || ojpEndpoint != null;
}
