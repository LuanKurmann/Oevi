import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:oevi_server/src/alerts.dart';
import 'package:oevi_server/src/cache.dart';
import 'package:oevi_server/src/config.dart';
import 'package:oevi_server/src/legal.dart';
import 'package:oevi_server/src/limits.dart';
import 'package:oevi_server/src/metrics.dart';
import 'package:oevi_server/src/siri_sx.dart';
import 'package:shelf/shelf.dart';
import 'package:xml/xml.dart';

/// Art einer erlaubten Fahrplan-Anfrage.
enum OjpRequestType { departures, locations, trips }

/// Erkennt eine erlaubte OJP-Anfrage und bildet den Schlüssel für den
/// Zwischenspeicher. Zeitstempel und Nachrichten-Kennungen fallen weg,
/// damit gleiche Anfragen verschiedener Geräte zusammenfallen.
/// `null` = nicht erlaubt oder kein gültiges XML.
({OjpRequestType type, String key})? classifyOjp(String body) {
  final XmlDocument doc;
  try {
    doc = XmlDocument.parse(body);
  } on XmlException {
    return null;
  }
  final names = {for (final e in doc.descendantElements) e.name.local};
  final found = [
    if (names.contains('OJPStopEventRequest')) OjpRequestType.departures,
    if (names.contains('OJPLocationInformationRequest'))
      OjpRequestType.locations,
    if (names.contains('OJPTripRequest')) OjpRequestType.trips,
  ];
  if (found.length != 1) return null; // keine oder mehrere
  final type = found.single;
  for (final e in doc.descendantElements.toList()) {
    if (e.name.local == 'DepArrTime' && type == OjpRequestType.trips) {
      // Bei Verbindungen zählt die Zeit, aber nur auf die Minute genau.
      final t = DateTime.tryParse(e.innerText.trim())?.toUtc();
      e.innerText = t == null
          ? ''
          : DateTime.utc(
              t.year,
              t.month,
              t.day,
              t.hour,
              t.minute,
            ).toIso8601String();
    } else if (_volatile.contains(e.name.local)) {
      e.remove();
    }
  }
  return (type: type, key: '${type.name}|${doc.toXmlString()}');
}

const _volatile = {'RequestTimestamp', 'MessageIdentifier', 'DepArrTime'};

/// Erlaubte Parameter für das Wetter und ihr Schlüssel. Koordinaten werden
/// auf 2 Nachkommastellen (rund 1 km) gerundet. `null` = ungültig.
({Map<String, String> query, String key})? normalizeWeather(
  Map<String, String> params,
) {
  final lat = double.tryParse(params['latitude'] ?? '');
  final lon = double.tryParse(params['longitude'] ?? '');
  if (lat == null || lon == null || lat.abs() > 90 || lon.abs() > 180) {
    return null;
  }
  final current = params['current'] ?? 'weather_code,temperature_2m';
  if (!RegExp(r'^[a-z0-9_,]{1,200}$').hasMatch(current)) return null;
  final query = {
    'latitude': lat.toStringAsFixed(2),
    'longitude': lon.toStringAsFixed(2),
    'current': current,
  };
  return (
    query: query,
    key: 'weather|${query['latitude']}|${query['longitude']}|$current',
  );
}

/// Der Övi-Server: Proxy mit Zwischenspeicher, Limits und Monitoring.
///
/// - `POST /ojp` – Fahrplan (Abfahrten, Haltestellensuche, Verbindungen)
/// - `GET /weather` – aktuelles Wetter (Open-Meteo)
/// - `GET /healthz` – für Dokploy/Docker
/// - `GET /stats`, `GET /metrics` – nur mit `STATS_TOKEN`
///
/// Speichert und loggt keine IP-Adressen, Standorte oder Anfrageinhalte.
final class OeviServer {
  new({
    required this.config,
    required http.Client client,
    DateTime Function()? clock,
  }) : _client = client,
       _clock = clock ?? DateTime.now {
    final now = _clock();
    metrics = Metrics(now);
    alerts = Alerts(
      webhook: config.alertWebhook,
      client: client,
      clock: _clock,
    );
    _perMinute = SlidingWindow(
      config.upstreamPerMinute,
      const Duration(minutes: 1),
    );
    _perDay = DailyBudget(config.upstreamPerDay);
    _clients = ClientLimiter(config.clientPerMinute);
    _cache = ResponseCache(maxEntries: config.maxCacheEntries);
    siriSx = SiriSxFeed(
      urls: config.siriSxUrls,
      apiKey: config.siriSxApiKey,
      client: client,
      metrics: metrics,
      interval: config.siriSxInterval,
      clock: _clock,
    );
  }

  final ServerConfig config;
  final http.Client _client;
  final DateTime Function() _clock;
  late final Metrics metrics;
  late final Alerts alerts;

  /// Störungen schweizweit (nur mit `SIRI_SX_API_KEY`).
  late final SiriSxFeed siriSx;
  late final SlidingWindow _perMinute;
  late final DailyBudget _perDay;
  late final ClientLimiter _clients;
  late final ResponseCache _cache;
  final SlidingWindow _weatherPerMinute = SlidingWindow(
    120,
    const Duration(minutes: 1),
  );
  int _failuresInRow = 0;

  static const _xml = 'application/xml; charset=utf-8';
  static const _timeout = Duration(seconds: 10);

  Handler get handler => (request) async {
    try {
      return await _route(request);
    } on Object catch (e) {
      stderr.writeln('Unerwarteter Fehler: ${e.runtimeType}');
      return _text(500, 'Interner Fehler');
    }
  };

  Future<Response> _route(Request request) {
    final path = request.url.path;
    return switch ((request.method, path)) {
      ('GET' || 'HEAD', 'healthz' || '') => Future.syncValue(_health()),
      ('POST', 'ojp') => _ojp(request),
      ('GET', 'weather') => _weather(request),
      ('GET', 'stats') => Future.syncValue(_guarded(request, _stats)),
      ('GET', 'metrics') => Future.syncValue(_guarded(request, _metrics)),
      ('GET', 'disruptions') => Future.syncValue(_disruptions(request)),
      ('GET' || 'HEAD', 'datenschutz' || 'impressum') => Future.syncValue(
        _legal(request, path),
      ),
      (_, 'ojp' || 'weather' || 'stats' || 'metrics' || 'disruptions') =>
        Future.syncValue(_text(405, 'Methode nicht erlaubt')),
      _ => Future.syncValue(_text(404, 'Nicht gefunden')),
    };
  }

  Response _health() => Response.ok(
    jsonEncode({'status': 'ok'}),
    headers: {'content-type': 'application/json'},
  );

  /// Störungen zu Linien (`line=`) und Haltestellen (`stop=`), je höchstens
  /// 50; ohne Filter alle. Antwortet aus dem Speicher, nie mit einer
  /// Anfrage an die API.
  Response _disruptions(Request request) {
    const route = 'disruptions';
    if (!_clients.tryAcquire(_clientOf(request), _clock())) {
      metrics.request(route, 'rejected_client');
      return _text(429, 'Zu viele Anfragen', retryAfter: 60);
    }
    final params = request.url.queryParametersAll;
    final lines = {...?params['line']};
    final stops = {...?params['stop']};
    if (lines.length > 50 || stops.length > 50) {
      metrics.request(route, 'bad_request');
      return _text(400, 'Zu viele Filter');
    }
    metrics.request(route, siriSx.configured ? 'ok' : 'off');
    return Response.ok(
      jsonEncode(
        siriSx.query(
          lines: lines,
          stops: stops,
          lang: pickLanguage(request.url.queryParameters['lang'], null),
        ),
      ),
      headers: {
        'content-type': 'application/json; charset=utf-8',
        'cache-control': 'public, max-age=60',
      },
    );
  }

  /// Datenschutzerklärung und Impressum als HTML, Sprache per `?lang=`
  /// oder `Accept-Language`.
  Response _legal(Request request, String path) {
    final lang = pickLanguage(
      request.url.queryParameters['lang'],
      request.headers['accept-language'],
    );
    return Response.ok(
      renderLegal(path, lang),
      headers: {
        'content-type': 'text/html; charset=utf-8',
        'content-language': lang,
        'cache-control': 'public, max-age=3600',
        'content-security-policy':
            "default-src 'none'; style-src 'unsafe-inline'",
        'vary': 'Accept-Language',
      },
    );
  }

  // --- Fahrplan -------------------------------------------------------------

  Future<Response> _ojp(Request request) async {
    const route = 'ojp';
    final now = _clock();
    if (!_clients.tryAcquire(_clientOf(request), now)) {
      metrics.request(route, 'rejected_client');
      return _text(429, 'Zu viele Anfragen', retryAfter: 60);
    }
    final body = await _readBody(request);
    if (body == null) {
      metrics.request(route, 'too_large');
      return _text(413, 'Anfrage zu gross');
    }
    final kind = classifyOjp(body);
    if (kind == null) {
      metrics.request(route, 'bad_request');
      return _text(
        400,
        'Nur Abfahrten, Haltestellen und Verbindungen sind erlaubt',
      );
    }
    final ttl = switch (kind.type) {
      OjpRequestType.departures => config.departuresTtl,
      OjpRequestType.locations => config.locationsTtl,
      OjpRequestType.trips => config.tripsTtl,
    };

    final fresh = _cache.fresh(kind.key, ttl, now);
    if (fresh != null) return _serve(route, fresh, CacheOutcome.hit);
    final running = _cache.inFlight(kind.key);
    if (running != null) {
      try {
        return _serve(route, await running, CacheOutcome.coalesced);
      } on _UpstreamFailure {
        return _fallback(
          route,
          kind.key,
          ttl,
          502,
          'Fahrplan nicht erreichbar',
        );
      }
    }

    if (!_perMinute.tryAcquire(now)) {
      metrics.request(route, 'budget_minute');
      unawaited(
        alerts.notify(
          'minute',
          'Övi-Server: Minutenlimit der Fahrplan-API erreicht '
              '(${config.upstreamPerMinute}/min). Antworten kommen aus dem '
              'Zwischenspeicher oder werden abgewiesen.',
        ),
      );
      return _fallback(
        route,
        kind.key,
        ttl,
        503,
        'Gerade viel los, bitte gleich nochmals',
        retryAfter: _perMinute.retryAfter(now).inSeconds + 1,
      );
    }
    if (!_perDay.tryAcquire(now)) {
      metrics.request(route, 'budget_day');
      unawaited(
        alerts.notify(
          'day-exhausted',
          'Övi-Server: Tageskontingent der Fahrplan-API aufgebraucht '
              '(${config.upstreamPerDay}).',
        ),
      );
      return _fallback(
        route,
        kind.key,
        ttl,
        503,
        'Tageskontingent aufgebraucht',
        retryAfter: _perDay.retryAfter(now).inSeconds,
      );
    }
    _checkDailyUsage(now);

    try {
      final response = await _cache.run(kind.key, () => _fetchOjp(body));
      if (response.status == 200) _cache.put(kind.key, response);
      return _serve(route, response, CacheOutcome.miss);
    } on _UpstreamFailure catch (f) {
      return _fallback(route, kind.key, ttl, f.status, f.message);
    }
  }

  Future<CachedResponse> _fetchOjp(String body) async {
    final http.Response r;
    try {
      r = await _client
          .post(
            Uri.parse(config.ojpEndpoint),
            headers: {
              'Authorization': 'Bearer ${config.ojpApiKey}',
              'Content-Type': _xml,
              'User-Agent': 'Oevi-Server',
            },
            body: body,
          )
          .timeout(_timeout);
    } on Object {
      metrics.upstream('ojp', 0);
      _failed('Fahrplan-API nicht erreichbar (Zeitüberschreitung/Netz)');
      throw const _UpstreamFailure(504, 'Fahrplan nicht erreichbar');
    }
    metrics
      ..upstream('ojp', r.statusCode)
      ..quotaHeaders(r.headers);
    _checkReportedQuota();
    if (r.statusCode == 429) {
      _failed('Fahrplan-API meldet 429 (Limit erreicht)', key: 'upstream-429');
      throw const _UpstreamFailure(
        503,
        'Gerade viel los, bitte gleich nochmals',
      );
    }
    if (r.statusCode >= 500) {
      _failed('Fahrplan-API antwortet mit ${r.statusCode}');
      throw const _UpstreamFailure(502, 'Fahrplan gestört');
    }
    if (r.statusCode == 401 || r.statusCode == 403) {
      _failed(
        'Fahrplan-API lehnt den Schlüssel ab (${r.statusCode}). '
        'OJP_API_KEY prüfen.',
        key: 'auth',
      );
    } else {
      _failuresInRow = 0;
    }
    return CachedResponse(
      status: r.statusCode,
      body: r.bodyBytes,
      contentType: r.headers['content-type'] ?? _xml,
      storedAt: _clock(),
    );
  }

  void _failed(String message, {String key = 'upstream'}) {
    _failuresInRow++;
    metrics.lastUpstreamError = _clock();
    if (key != 'upstream' || _failuresInRow >= 5) {
      unawaited(alerts.notify(key, 'Övi-Server: $message'));
    }
  }

  void _checkDailyUsage(DateTime now) {
    final used = _perDay.used(now);
    final limit = config.upstreamPerDay;
    if (limit == 0 || used * 100 < limit * config.alertDailyPercent) return;
    final u = now.toUtc();
    unawaited(
      alerts.notify(
        'day-${u.year}-${u.month}-${u.day}',
        'Övi-Server: $used von $limit Fahrplan-Anfragen heute verbraucht '
            '(${config.alertDailyPercent} %-Schwelle).',
        every: const Duration(days: 1),
      ),
    );
  }

  /// Warnt anhand des Kontingents, das die Fahrplan-API selbst meldet
  /// (`X-Quota-Remaining`/`X-Quota-Limit`). Wichtig, wenn derselbe
  /// Schlüssel auch anderswo genutzt wird.
  void _checkReportedQuota() {
    final quota = metrics.quota;
    final remaining = quota['x-quota-remaining'];
    final limit = quota['x-quota-limit'];
    if (remaining == null || limit == null || limit <= 0) return;
    final usedPercent = (limit - remaining) * 100 / limit;
    if (usedPercent < config.alertDailyPercent) return;
    final u = _clock().toUtc();
    unawaited(
      alerts.notify(
        'quota-${u.year}-${u.month}-${u.day}',
        'Övi-Server: Kontingent des API-Schlüssels zu '
            '${usedPercent.round()} % verbraucht (noch ${remaining.round()} '
            'von ${limit.round()}, laut opentransportdata.swiss).',
        every: const Duration(days: 1),
      ),
    );
  }

  // --- Wetter ---------------------------------------------------------------

  Future<Response> _weather(Request request) async {
    const route = 'weather';
    final now = _clock();
    if (!_clients.tryAcquire(_clientOf(request), now)) {
      metrics.request(route, 'rejected_client');
      return _text(429, 'Zu viele Anfragen', retryAfter: 60);
    }
    final normalized = normalizeWeather(request.url.queryParameters);
    if (normalized == null) {
      metrics.request(route, 'bad_request');
      return _text(400, 'Ungültige Koordinaten');
    }
    final ttl = config.weatherTtl;
    final fresh = _cache.fresh(normalized.key, ttl, now);
    if (fresh != null) return _serve(route, fresh, CacheOutcome.hit);
    final running = _cache.inFlight(normalized.key);
    if (running != null) {
      try {
        return _serve(route, await running, CacheOutcome.coalesced);
      } on _UpstreamFailure {
        return _fallback(route, normalized.key, ttl, 502, 'Wetter gestört');
      }
    }
    if (!_weatherPerMinute.tryAcquire(now)) {
      metrics.request(route, 'budget_minute');
      return _fallback(route, normalized.key, ttl, 503, 'Gerade viel los');
    }
    try {
      final response = await _cache.run(
        normalized.key,
        () => _fetchWeather(normalized.query),
      );
      if (response.status == 200) _cache.put(normalized.key, response);
      return _serve(route, response, CacheOutcome.miss);
    } on _UpstreamFailure catch (f) {
      return _fallback(route, normalized.key, ttl, f.status, f.message);
    }
  }

  Future<CachedResponse> _fetchWeather(Map<String, String> query) async {
    final http.Response r;
    try {
      r = await _client
          .get(
            Uri.parse(config.weatherEndpoint).replace(queryParameters: query),
            headers: {'User-Agent': 'Oevi-Server'},
          )
          .timeout(_timeout);
    } on Object {
      metrics.upstream('weather', 0);
      throw const _UpstreamFailure(504, 'Wetter nicht erreichbar');
    }
    metrics.upstream('weather', r.statusCode);
    if (r.statusCode == 429 || r.statusCode >= 500) {
      throw _UpstreamFailure(r.statusCode == 429 ? 503 : 502, 'Wetter gestört');
    }
    return CachedResponse(
      status: r.statusCode,
      body: r.bodyBytes,
      contentType: r.headers['content-type'] ?? 'application/json',
      storedAt: _clock(),
    );
  }

  // --- Gemeinsam ------------------------------------------------------------

  Response _serve(String route, CachedResponse r, CacheOutcome outcome) {
    metrics.request(route, outcome.name);
    return Response(
      r.status,
      body: r.body,
      headers: {'content-type': r.contentType, 'x-oevi-cache': outcome.name},
    );
  }

  /// Notlösung: veraltete Antwort, falls vorhanden, sonst Fehler.
  Response _fallback(
    String route,
    String key,
    Duration ttl,
    int status,
    String message, {
    int? retryAfter,
  }) {
    final stale = _cache.stale(key, ttl, config.staleFor, _clock());
    if (stale != null) return _serve(route, stale, CacheOutcome.stale);
    metrics.request(route, 'error_$status');
    return _text(status, message, retryAfter: retryAfter ?? 30);
  }

  Future<String?> _readBody(Request request) async {
    final declared = request.contentLength;
    if (declared != null && declared > config.maxBodyBytes) return null;
    final bytes = <int>[];
    await for (final chunk in request.read()) {
      bytes.addAll(chunk);
      if (bytes.length > config.maxBodyBytes) return null;
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  /// Adresse nur für das Limit je Gerät; sie bleibt im Speicher.
  String _clientOf(Request request) {
    if (config.trustProxy) {
      final forwarded = request.headers['x-forwarded-for'];
      if (forwarded != null && forwarded.trim().isNotEmpty) {
        return forwarded.split(',').first.trim();
      }
    }
    final info = request.context['shelf.io.connection_info'];
    return info is HttpConnectionInfo
        ? info.remoteAddress.address
        : 'unbekannt';
  }

  Response _guarded(Request request, Response Function() build) {
    final token = config.statsToken;
    if (token.isEmpty) return _text(404, 'Nicht gefunden');
    final auth = request.headers['authorization'] ?? '';
    final given = auth.startsWith('Bearer ')
        ? auth.substring(7)
        : request.url.queryParameters['token'] ?? '';
    if (!_constantTimeEquals(given, token)) {
      return _text(401, 'Token fehlt oder falsch');
    }
    return build();
  }

  Map<String, num> _gauges(DateTime now) => {
    'oevi_upstream_day_used': _perDay.used(now),
    'oevi_upstream_day_limit': config.upstreamPerDay,
    'oevi_upstream_minute_used': _perMinute.used(now),
    'oevi_upstream_minute_limit': config.upstreamPerMinute,
    'oevi_cache_entries': _cache.length,
    'oevi_clients_active': _clients.size,
  };

  Response _stats() {
    final now = _clock();
    return Response.ok(
      metrics.toJsonString(
        now: now,
        extra: {
          'limits': _gauges(now),
          'alerts': alerts.recent,
          'alertWebhook': config.alertWebhook != null,
        },
      ),
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }

  Response _metrics() {
    final now = _clock();
    return Response.ok(
      metrics.toPrometheus(now: now, gauges: _gauges(now)),
      headers: {'content-type': 'text/plain; version=0.0.4'},
    );
  }

  Response _text(int status, String message, {int? retryAfter}) => Response(
    status,
    body: message,
    headers: {
      'content-type': 'text/plain; charset=utf-8',
      'retry-after': ?retryAfter?.toString(),
    },
  );
}

final class _UpstreamFailure implements Exception {
  const new(this.status, this.message);
  final int status;
  final String message;
}

bool _constantTimeEquals(String a, String b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diff == 0;
}
