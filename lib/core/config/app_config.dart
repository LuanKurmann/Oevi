/// Build-Konfiguration aus `--dart-define` bzw. `--dart-define-from-file`.
///
/// Der API-Key wird nie im Repository gespeichert. Lokal:
/// `flutter run --dart-define-from-file=config/dev.local.json`
/// (Vorlage: `config/example.json`). Für Veröffentlichungen:
/// `--dart-define=OEVI_SERVER=https://oevi.kurmann.dev` – dann laufen
/// Fahrplan und Wetter über den Övi-Server, und im APK steckt kein Key.
class AppConfig {
  const new({
    required this.ojpApiKey,
    this.ojpEndpoint,
    this.weatherEndpoint,
    this.disruptionsEndpoint,
  });

  /// Liest die Werte aus der Build-Umgebung.
  factory fromEnvironment() => AppConfig.fromValues(
    ojpApiKey: const String.fromEnvironment('OJP_API_KEY'),
    ojpEndpoint: const String.fromEnvironment('OJP_ENDPOINT'),
    server: const String.fromEnvironment('OEVI_SERVER'),
  );

  /// Baut die Konfiguration aus Texten (leer = nicht gesetzt). Ein Server
  /// ([server]) ersetzt die Endpunkte für Fahrplan (`/ojp`) und Wetter
  /// (`/weather`); ein ausdrücklicher [ojpEndpoint] hat Vorrang.
  factory fromValues({
    required String ojpApiKey,
    required String ojpEndpoint,
    required String server,
  }) {
    final base = server.trim().isEmpty
        ? null
        : Uri.parse(server.trim().replaceFirst(RegExp(r'/+$'), ''));
    Uri? at(String path) => base?.replace(path: '${base.path}/$path');
    return AppConfig(
      ojpApiKey: ojpApiKey,
      ojpEndpoint: ojpEndpoint.trim().isNotEmpty
          ? Uri.parse(ojpEndpoint.trim())
          : at('ojp'),
      weatherEndpoint: at('weather'),
      disruptionsEndpoint: at('disruptions'),
    );
  }

  /// API-Key für opentransportdata.swiss (leer = über Proxy ohne Key).
  final String ojpApiKey;

  /// Abweichender Endpunkt, z. B. der Övi-Server. `null` = Standard.
  final Uri? ojpEndpoint;

  /// Wetter über den Övi-Server. `null` = direkt bei Open-Meteo.
  final Uri? weatherEndpoint;

  /// Schweizweite Störungen (SIRI-SX) – nur über den Övi-Server.
  final Uri? disruptionsEndpoint;

  /// Ist ein Zugang zur Fahrplan-API konfiguriert?
  bool get hasOjpAccess => ojpApiKey.isNotEmpty || ojpEndpoint != null;
}
