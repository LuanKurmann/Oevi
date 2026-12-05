import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:oevi_server/src/metrics.dart';
import 'package:xml/xml.dart';

/// Eine Störungsmeldung aus dem SIRI-SX-Feed, auf das Nötige gekürzt.
final class SxSituation {
  const new({
    required this.id,
    required this.version,
    required this.planned,
    required this.validity,
    required this.texts,
    required this.lines,
    required this.stops,
    this.severity,
  });

  final String id;
  final int version;
  final bool planned;
  final String? severity;

  /// Gültigkeit (UTC); `end == null` = offen.
  final List<({DateTime start, DateTime? end})> validity;

  /// Texte je Sprache: summary, description, consequence, recommendation …
  final Map<String, Map<String, String>> texts;

  /// Betroffene Linien (LineRef und veröffentlichte Namen).
  final Set<String> lines;

  /// Betroffene Haltestellen (Referenzen und Namen).
  final Set<String> stops;

  /// Gilt jetzt oder später noch (abgelaufene Meldungen fallen weg).
  bool isRelevantAt(DateTime now) =>
      validity.isEmpty ||
      validity.any((p) => p.end == null || p.end!.isAfter(now));

  Map<String, Object?> toJson(String lang) {
    final text = texts[lang] ?? texts['de'] ?? texts.values.firstOrNull ?? {};
    return {
      'id': id,
      'version': version,
      'planned': planned,
      'severity': ?severity,
      'validity': [
        for (final p in validity)
          {
            'start': p.start.toIso8601String(),
            if (p.end != null) 'end': p.end!.toIso8601String(),
          },
      ],
      ...text,
      'lines': lines.toList()..sort(),
      'stops': stops.toList()..sort(),
    };
  }
}

/// Liest `PtSituationElement`s aus einer SIRI-SX-Antwort. Unvollständige
/// Meldungen (ohne Nummer) fallen weg, doppelte zählen in höchster Version.
List<SxSituation> parseSiriSx(String body) {
  final XmlDocument doc;
  try {
    doc = XmlDocument.parse(body);
  } on XmlException {
    throw const FormatException('Kein gültiges XML');
  }
  final byId = <String, SxSituation>{};
  for (final el in doc.descendantElements) {
    if (el.name.local != 'PtSituationElement') continue;
    final s = _situation(el);
    if (s == null) continue;
    final known = byId[s.id];
    if (known == null || s.version >= known.version) byId[s.id] = s;
  }
  return byId.values.toList();
}

Iterable<XmlElement> _named(XmlElement e, String name) =>
    e.descendantElements.where((d) => d.name.local == name);

String? _text(XmlElement e, String name) {
  final t = _named(e, name).firstOrNull?.innerText.trim();
  return t == null || t.isEmpty ? null : t;
}

String _lang(XmlElement e) =>
    (e.attributes.where((a) => a.name.local == 'lang').firstOrNull?.value ??
            'de')
        .toLowerCase();

SxSituation? _situation(XmlElement el) {
  final id = _text(el, 'SituationNumber');
  if (id == null) return null;
  final validity = <({DateTime start, DateTime? end})>[];
  for (final p in _named(el, 'ValidityPeriod')) {
    final start = DateTime.tryParse(_text(p, 'StartTime') ?? '')?.toUtc();
    if (start == null) continue;
    validity.add((
      start: start,
      end: DateTime.tryParse(_text(p, 'EndTime') ?? '')?.toUtc(),
    ));
  }
  final texts = <String, Map<String, String>>{};
  void add(String field, Iterable<XmlElement> nodes) {
    for (final n in nodes) {
      final t = n.innerText.trim();
      if (t.isEmpty) continue;
      texts.putIfAbsent(_lang(n), () => {}).putIfAbsent(field, () => t);
    }
  }

  // Schweizer Feed: Texte in PublishingActions/…/TextualContent, sonst
  // direkt unter der Meldung (SIRI-Standard).
  for (final (field, inner, outer) in [
    ('summary', 'SummaryText', 'Summary'),
    ('reason', 'ReasonText', 'ReasonName'),
    ('description', 'DescriptionText', 'Description'),
    ('consequence', 'ConsequenceText', 'Consequence'),
    ('recommendation', 'RecommendationText', 'Advice'),
    ('duration', 'DurationText', 'Duration'),
  ]) {
    add(field, _named(el, inner));
    add(field, el.childElements.where((c) => c.name.local == outer));
  }
  final lines = <String>{};
  final stops = <String>{};
  for (final affects in _named(el, 'Affects')) {
    for (final n in [
      ..._named(affects, 'LineRef'),
      ..._named(affects, 'PublishedLineName'),
    ]) {
      final t = n.innerText.trim();
      if (t.isNotEmpty) lines.add(t);
    }
    for (final n in [
      ..._named(affects, 'StopPlaceRef'),
      ..._named(affects, 'StopPointRef'),
      ..._named(affects, 'StopPlaceName'),
      ..._named(affects, 'PlaceName'),
    ]) {
      final t = n.innerText.trim();
      if (t.isNotEmpty) stops.add(t);
    }
  }
  return SxSituation(
    id: id,
    version: int.tryParse(_text(el, 'Version') ?? '') ?? 0,
    planned: _text(el, 'Planned')?.toLowerCase() == 'true',
    severity: el.childElements
        .where((c) => c.name.local == 'Severity')
        .firstOrNull
        ?.innerText
        .trim(),
    validity: validity,
    texts: texts,
    lines: lines,
    stops: stops,
  );
}

/// Holt den SIRI-SX-Feed regelmässig (eine Anfrage je URL und Intervall,
/// unabhängig von der Zahl der Geräte) und hält die Meldungen im Speicher.
/// Ohne Schlüssel bleibt alles aus.
final class SiriSxFeed {
  new({
    required this.urls,
    required this.apiKey,
    required this._client,
    required this._metrics,
    this.interval = const Duration(minutes: 10),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final List<Uri> urls;
  final String apiKey;
  final Duration interval;
  final http.Client _client;
  final Metrics _metrics;
  final DateTime Function() _clock;

  List<SxSituation> _situations = const [];
  DateTime? updatedAt;
  Timer? _timer;

  /// HTTP-Status der letzten Abfrage je URL (0 = keine Antwort, -1 = nicht
  /// lesbar), für die Fehlersuche ohne Zugang zu den Logs.
  final Map<String, int> lastStatus = {};

  bool get configured => apiKey.isNotEmpty && urls.isNotEmpty;

  List<SxSituation> get situations => _situations;

  /// Startet das regelmässige Abholen (sofort und dann alle [interval]).
  void start() {
    if (!configured || _timer != null) return;
    unawaited(refresh());
    _timer = Timer.periodic(interval, (_) => unawaited(refresh()));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Holt alle URLs. Fällt eine aus, bleiben ihre bisherigen Meldungen
  /// nicht erhalten, die der anderen schon; bei Totalausfall bleibt der
  /// alte Stand.
  Future<void> refresh() async {
    if (!configured) return;
    final merged = <String, SxSituation>{};
    var ok = 0;
    for (final url in urls) {
      try {
        final r = await _client
            .get(
              url,
              headers: {
                'Authorization': 'Bearer $apiKey',
                'User-Agent': 'Oevi-Server',
              },
            )
            .timeout(const Duration(seconds: 30));
        _metrics.upstream('siri_sx', r.statusCode);
        lastStatus[url.path] = r.statusCode;
        if (r.statusCode != 200) continue;
        final List<SxSituation> parsed;
        try {
          parsed = parseSiriSx(utf8.decode(r.bodyBytes, allowMalformed: true));
        } on FormatException {
          lastStatus[url.path] = -1;
          continue;
        }
        for (final s in parsed) {
          final known = merged[s.id];
          if (known == null || s.version >= known.version) merged[s.id] = s;
        }
        ok++;
      } on Object {
        _metrics.upstream('siri_sx', 0);
        lastStatus[url.path] = 0;
      }
    }
    if (ok == 0) return;
    final now = _clock().toUtc();
    _situations = [
      for (final s in merged.values)
        if (s.isRelevantAt(now)) s,
    ];
    updatedAt = now;
  }

  /// Meldungen zu [lines] oder [stops] (leer = alle), höchstens [limit].
  Map<String, Object?> query({
    required Set<String> lines,
    required Set<String> stops,
    required String lang,
    int limit = 300,
  }) {
    final now = _clock().toUtc();
    bool matches(SxSituation s) =>
        (lines.isEmpty && stops.isEmpty) ||
        s.lines.any(lines.contains) ||
        s.stops.any(stops.contains);
    final hits = [
      for (final s in _situations)
        if (s.isRelevantAt(now) && matches(s)) s,
    ];
    return {
      'available': configured && updatedAt != null,
      'configured': configured,
      'feeds': lastStatus,
      'updatedAt': ?updatedAt?.toIso8601String(),
      'situations': [for (final s in hits.take(limit)) s.toJson(lang)],
    };
  }
}
