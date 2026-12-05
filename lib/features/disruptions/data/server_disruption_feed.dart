import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/disruptions/domain/disruption_feed.dart';

/// Schweizweite Störungen vom Övi-Server (`GET /disruptions`). Gesendet
/// werden nur Haltestellen-Kennungen und die Sprache.
class ServerDisruptionFeed implements DisruptionFeed {
  new(
    this._client,
    this.endpoint, {
    this.timeout = const Duration(seconds: 10),
  });

  final http.Client _client;
  final Uri endpoint;
  final Duration timeout;

  /// Höchstens so viele Haltestellen je Anfrage (Grenze des Servers).
  static const int maxStops = 50;

  @override
  Future<Result<NetworkDisruptions>> fetch({
    required String language,
    Set<String> stops = const {},
  }) async {
    final uri = endpoint.replace(
      queryParameters: {
        if (stops.isNotEmpty) 'stop': stops.take(maxStops).toList(),
        'lang': language,
      },
    );
    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: {'User-Agent': 'Oevi-App'})
          .timeout(timeout);
    } on TimeoutException {
      return const Result.err(Failure.offline);
    } on http.ClientException {
      return const Result.err(Failure.offline);
    }
    final code = response.statusCode;
    if (code == 429) return const Result.err(Failure.rateLimited);
    if (code >= 500) return const Result.err(Failure.serviceUnavailable);
    if (code != 200) return const Result.err(Failure.invalidData);
    return parseServerDisruptions(
      utf8.decode(response.bodyBytes, allowMalformed: true),
    );
  }
}

/// Liest die Antwort von `/disruptions`.
Result<NetworkDisruptions> parseServerDisruptions(String body) {
  final Object? json;
  try {
    json = jsonDecode(body);
  } on FormatException {
    return const Result.err(Failure.invalidData);
  }
  if (json is! Map<String, Object?>) {
    return const Result.err(Failure.invalidData);
  }
  final list = json['situations'];
  return Result.ok((
    available: json['available'] == true,
    updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    items: [
      if (list is List)
        for (final s in list)
          if (s is Map<String, Object?>) ?_situation(s),
    ],
  ));
}

/// Ende einer Gültigkeit. Der Feed schreibt für „bis auf Weiteres“ ein
/// Datum weit in der Zukunft (z. B. 2500-12-31) – das gilt als offen.
DateTime? _end(Object? value) {
  final end = DateTime.tryParse(value as String? ?? '');
  return end == null || end.year >= 2100 ? null : end;
}

NetworkDisruption? _situation(Map<String, Object?> s) {
  final id = s['id'];
  final summary = s['summary'] ?? s['description'];
  if (id is! String || summary is! String) return null;
  List<String> strings(Object? v) => [
    if (v is List)
      for (final x in v)
        if (x is String && x.trim().isNotEmpty) x.trim(),
  ];
  final lines = strings(s['lines']);
  final stops = strings(s['stops']);
  String? text(String key) => s[key] is String ? s[key]! as String : null;
  final reason = text('reason');
  final periods = s['validity'];
  final disruption = Disruption(
    id: id,
    title: summary,
    cause: DisruptionCause.classify(null, '${reason ?? ''} $summary'),
    planned: s['planned'] == true,
    severe: switch ((s['severity'] as String?)?.toLowerCase()) {
      'severe' || 'verysevere' => true,
      _ => false,
    },
    validity: [
      if (periods is List)
        for (final p in periods)
          if (p is Map<String, Object?>)
            if (DateTime.tryParse(p['start'] as String? ?? '')
                case final start?)
              (start: start, end: _end(p['end'])),
    ],
    reason: reason,
    description: summary == s['description'] ? null : text('description'),
    consequence: text('consequence'),
    recommendation: text('recommendation'),
    duration: text('duration'),
    // Interne Kennungen (z. B. `85:151:72`) sind keine Liniennamen.
    lines: [
      for (final l in lines)
        if (!l.contains(':')) l,
    ],
    stops: [
      for (final st in stops)
        if (!st.startsWith('ch:')) st,
    ],
  );
  return (
    disruption: disruption,
    stopRefs: {
      for (final st in stops)
        if (st.startsWith('ch:')) st,
    },
  );
}
