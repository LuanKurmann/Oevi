import 'dart:convert';

/// Zähler für `/stats` (JSON) und `/metrics` (Prometheus). Enthält keine
/// personenbezogenen Daten: keine Adressen, keine Haltestellen.
final class Metrics {
  new(this.startedAt);

  final DateTime startedAt;
  final Map<(String, String), int> _requests = {};
  final Map<(String, int), int> _upstream = {};
  final Map<String, num> _quota = {};
  DateTime? lastUpstreamError;

  /// Antworten an die App je Route und Ergebnis (hit, miss, stale, …).
  void request(String route, String outcome) =>
      _requests[(route, outcome)] = (_requests[(route, outcome)] ?? 0) + 1;

  /// Anfragen an opentransportdata.swiss bzw. Open-Meteo je Status (0 =
  /// keine Antwort, z. B. Zeitüberschreitung).
  void upstream(String api, int status) =>
      _upstream[(api, status)] = (_upstream[(api, status)] ?? 0) + 1;

  /// Limit-Angaben aus den Antwort-Headern der Fahrplan-API
  /// (`X-RateLimit-*`, `X-Quota-*`), sofern vorhanden.
  void quotaHeaders(Map<String, String> headers) {
    for (final MapEntry(:key, :value) in headers.entries) {
      final name = key.toLowerCase();
      if (!name.startsWith('x-ratelimit') && !name.startsWith('x-quota')) {
        continue;
      }
      final n = num.tryParse(value.trim());
      if (n != null) _quota[name] = n;
    }
  }

  int requestCount(String route, String outcome) =>
      _requests[(route, outcome)] ?? 0;

  int upstreamCount(String api) => _upstream.entries
      .where((e) => e.key.$1 == api)
      .fold(0, (sum, e) => sum + e.value);

  Map<String, num> get quota => Map.unmodifiable(_quota);

  Map<String, Object?> toJson({
    required DateTime now,
    required Map<String, Object?> extra,
  }) => {
    'startedAt': startedAt.toUtc().toIso8601String(),
    'uptimeSeconds': now.difference(startedAt).inSeconds,
    'requests': {
      for (final MapEntry(:key, :value) in _requests.entries)
        '${key.$1}.${key.$2}': value,
    },
    'upstream': {
      for (final MapEntry(:key, :value) in _upstream.entries)
        '${key.$1}.${key.$2}': value,
    },
    'upstreamQuotaHeaders': _quota,
    if (lastUpstreamError != null)
      'lastUpstreamError': lastUpstreamError!.toUtc().toIso8601String(),
    ...extra,
  };

  String toJsonString({
    required DateTime now,
    required Map<String, Object?> extra,
  }) =>
      const JsonEncoder.withIndent('  ')
          .convert(toJson(now: now, extra: extra));

  /// Prometheus-Textformat.
  String toPrometheus({
    required DateTime now,
    required Map<String, num> gauges,
  }) {
    final b = StringBuffer()
      ..writeln('# HELP oevi_requests_total Antworten an die App')
      ..writeln('# TYPE oevi_requests_total counter');
    for (final MapEntry(:key, :value) in _requests.entries) {
      b.writeln(
        'oevi_requests_total{route="${key.$1}",outcome="${key.$2}"} $value',
      );
    }
    b
      ..writeln('# HELP oevi_upstream_requests_total Anfragen an die Quellen')
      ..writeln('# TYPE oevi_upstream_requests_total counter');
    for (final MapEntry(:key, :value) in _upstream.entries) {
      b.writeln(
        'oevi_upstream_requests_total{api="${key.$1}",status="${key.$2}"} $value',
      );
    }
    b
      ..writeln('# HELP oevi_upstream_quota Limit-Header der Fahrplan-API')
      ..writeln('# TYPE oevi_upstream_quota gauge');
    for (final MapEntry(:key, :value) in _quota.entries) {
      b.writeln('oevi_upstream_quota{header="$key"} $value');
    }
    b
      ..writeln('# TYPE oevi_uptime_seconds gauge')
      ..writeln('oevi_uptime_seconds ${now.difference(startedAt).inSeconds}');
    for (final MapEntry(:key, :value) in gauges.entries) {
      b
        ..writeln('# TYPE $key gauge')
        ..writeln('$key $value');
    }
    return b.toString();
  }
}
