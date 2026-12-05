/// Einstellungen aus Umgebungsvariablen (in Dokploy unter „Environment“).
final class ServerConfig {
  const new({
    required this.ojpApiKey,
    this.port = 8080,
    this.ojpEndpoint = defaultOjpEndpoint,
    this.weatherEndpoint = defaultWeatherEndpoint,
    this.departuresTtl = const Duration(seconds: 20),
    this.locationsTtl = const Duration(hours: 1),
    this.tripsTtl = const Duration(seconds: 60),
    this.weatherTtl = const Duration(minutes: 15),
    this.staleFor = const Duration(minutes: 10),
    this.upstreamPerMinute = 45,
    this.upstreamPerDay = 19000,
    this.clientPerMinute = 60,
    this.maxBodyBytes = 16 * 1024,
    this.maxCacheEntries = 5000,
    this.statsToken = '',
    this.alertWebhook,
    this.alertDailyPercent = 80,
    this.trustProxy = true,
    this.siriSxFeeds = const [],
    this.siriSxInterval = const Duration(minutes: 5),
  });

  /// Liest [env] (z. B. `Platform.environment`). Fehlt `OJP_API_KEY`, wirft
  /// es: Ohne Schlüssel kann der Server nichts tun.
  factory fromEnvironment(Map<String, String> env) {
    String? text(String name) {
      final v = env[name]?.trim();
      return v == null || v.isEmpty ? null : v;
    }

    int number(String name, int fallback) {
      final v = text(name);
      if (v == null) return fallback;
      final n = int.tryParse(v);
      if (n == null || n < 0) {
        throw FormatException('$name muss eine Zahl ≥ 0 sein: $v');
      }
      return n;
    }

    Duration seconds(String name, Duration fallback) =>
        Duration(seconds: number(name, fallback.inSeconds));

    final key = text('OJP_API_KEY');
    if (key == null) {
      throw const FormatException('OJP_API_KEY fehlt');
    }
    final webhook = text('ALERT_WEBHOOK_URL');
    return ServerConfig(
      ojpApiKey: key,
      port: number('PORT', 8080),
      ojpEndpoint: text('OJP_ENDPOINT') ?? defaultOjpEndpoint,
      weatherEndpoint: text('WEATHER_ENDPOINT') ?? defaultWeatherEndpoint,
      departuresTtl: seconds(
        'CACHE_DEPARTURES_SECONDS',
        const Duration(seconds: 20),
      ),
      locationsTtl: seconds(
        'CACHE_LOCATIONS_SECONDS',
        const Duration(hours: 1),
      ),
      tripsTtl: seconds('CACHE_TRIPS_SECONDS', const Duration(seconds: 60)),
      weatherTtl: seconds('CACHE_WEATHER_SECONDS', const Duration(minutes: 15)),
      staleFor: seconds('CACHE_STALE_SECONDS', const Duration(minutes: 10)),
      upstreamPerMinute: number('UPSTREAM_PER_MINUTE', 45),
      upstreamPerDay: number('UPSTREAM_PER_DAY', 19000),
      clientPerMinute: number('CLIENT_PER_MINUTE', 60),
      maxBodyBytes: number('MAX_BODY_BYTES', 16 * 1024),
      maxCacheEntries: number('CACHE_MAX_ENTRIES', 5000),
      statsToken: text('STATS_TOKEN') ?? '',
      alertWebhook: webhook == null ? null : Uri.parse(webhook),
      alertDailyPercent: number('ALERT_DAILY_PERCENT', 80),
      trustProxy: text('TRUST_PROXY') != 'false',
      // Gleicher Schlüssel wie OJP, wenn beide Produkte daran hängen.
      // Jeder Feed hat im API-Manager einen eigenen Token; ohne Token
      // bleibt der Feed aus.
      siriSxFeeds: [
        for (final (url, keyName, fallback) in [
          ('SIRI_SX_UNPLANNED_URL', 'SIRI_SX_UNPLANNED_API_KEY', unplannedUrl),
          ('SIRI_SX_PLANNED_URL', 'SIRI_SX_PLANNED_API_KEY', plannedUrl),
        ])
          if (text(keyName) case final k?)
            (url: Uri.parse(text(url) ?? fallback), key: k),
      ],
      siriSxInterval: seconds(
        'SIRI_SX_INTERVAL_SECONDS',
        const Duration(minutes: 5),
      ),
    );
  }

  static const unplannedUrl =
      'https://api.opentransportdata.swiss/la/siri-sx-unplanned';
  static const plannedUrl =
      'https://api.opentransportdata.swiss/la/siri-sx-planned';

  static const defaultOjpEndpoint = 'https://api.opentransportdata.swiss/ojp20';
  static const defaultWeatherEndpoint =
      'https://api.open-meteo.com/v1/forecast';

  /// Schlüssel für opentransportdata.swiss (wird nie ausgegeben).
  final String ojpApiKey;
  final int port;
  final String ojpEndpoint;
  final String weatherEndpoint;

  /// Wie lange Antworten frisch bleiben.
  final Duration departuresTtl;
  final Duration locationsTtl;
  final Duration tripsTtl;
  final Duration weatherTtl;

  /// So lange darf eine abgelaufene Antwort noch als Notlösung dienen
  /// (Limit erreicht, Fahrplan-API gestört).
  final Duration staleFor;

  /// Obergrenzen für Anfragen an opentransportdata.swiss (Kontingent
  /// 50/min und 20 000/Tag, mit Reserve).
  final int upstreamPerMinute;
  final int upstreamPerDay;

  /// Obergrenze je Gerät (IP-Adresse, nur flüchtig im Speicher).
  final int clientPerMinute;
  final int maxBodyBytes;
  final int maxCacheEntries;

  /// Schützt `/stats` und `/metrics`. Leer = beide abgeschaltet.
  final String statsToken;

  /// Webhook für Warnungen (Slack-, Discord- oder Mattermost-kompatibel).
  final Uri? alertWebhook;

  /// Ab diesem Anteil des Tageskontingents kommt eine Warnung.
  final int alertDailyPercent;

  /// Hinter Traefik (Dokploy): Client-Adresse aus `X-Forwarded-For`.
  final bool trustProxy;

  /// SIRI-SX-Feeds (ungeplant, geplant) mit je eigenem Token.
  final List<SiriSxSource> siriSxFeeds;

  /// Wie oft der Feed geholt wird.
  final Duration siriSxInterval;
}

/// Ein SIRI-SX-Feed mit seinem Token.
typedef SiriSxSource = ({Uri url, String key});
