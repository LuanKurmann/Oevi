import 'package:meta/meta.dart';

/// Ursache einer Störung, wie Övi sie bebildert.
enum DisruptionCause {
  construction,
  weather,
  technical,
  accident,
  event,
  other;

  /// Liest den gespeicherten Namen, unbekannt → [other].
  static DisruptionCause fromName(String? name) =>
      values.firstWhere((c) => c.name == name, orElse: () => other);

  /// Aus dem SIRI-`AlertCause` und – falls der fehlt oder unbestimmt ist –
  /// aus dem Grundtext (de/fr/it/en). Echte Meldungen kommen oft mit
  /// `undefinedAlertCause`, nennen den Grund aber im Text.
  static DisruptionCause classify(String? alertCause, String? reasonText) =>
      _fromAlertCause(alertCause) ?? _fromText(reasonText) ?? other;

  static DisruptionCause? _fromAlertCause(String? cause) {
    final c = cause?.toLowerCase() ?? '';
    if (c.isEmpty || c.contains('undefined') || c.contains('unknown')) {
      return null;
    }
    for (final (cause, words) in _alertCauses) {
      if (words.any(c.contains)) return cause;
    }
    return null;
  }

  static DisruptionCause? _fromText(String? text) {
    final t = text?.toLowerCase() ?? '';
    if (t.isEmpty) return null;
    for (final (cause, words) in _keywords) {
      if (words.any(t.contains)) return cause;
    }
    return null;
  }
}

/// Teilwörter der SIRI-`AlertCause`-Werte.
const List<(DisruptionCause, List<String>)> _alertCauses = [
  // Unfall zuerst: „personUnderTrain“ enthält sonst „rain“ o. ä.
  (
    DisruptionCause.accident,
    [
      'accident',
      'collision',
      'person',
      'emergency',
      'medical',
      'injur',
      'fire',
    ],
  ),
  (
    DisruptionCause.construction,
    ['construction', 'maintenance', 'roadwork', 'repair'],
  ),
  (
    DisruptionCause.weather,
    [
      'weather',
      'snow',
      'frost',
      'icing',
      'flood',
      'storm',
      'wind',
      'heavyrain',
      'avalanche',
      'landslide',
      'rockfall',
      'fallentree',
      'lightning',
      'hightemperature',
      'fog',
    ],
  ),
  (
    DisruptionCause.technical,
    [
      'technical',
      'signal',
      'power',
      'vehicle',
      'failure',
      'breakdown',
      'points',
      'traction',
      'overhead',
      'defective',
      'equipment',
    ],
  ),
  (
    DisruptionCause.event,
    [
      'event',
      'demonstration',
      'march',
      'match',
      'festival',
      'procession',
      'sport',
    ],
  ),
];

/// Stichwörter im Grundtext (klein geschrieben, ohne Akzente unnötig).
const List<(DisruptionCause, List<String>)> _keywords = [
  (
    DisruptionCause.construction,
    [
      'bauarbeit',
      'baustelle',
      'unterhalt',
      'travaux',
      'chantier',
      'lavori',
      'cantiere',
      'construction',
      'maintenance',
      'engineering work',
    ],
  ),
  (
    DisruptionCause.weather,
    [
      'unwetter',
      'schnee',
      'sturm',
      'hochwasser',
      'lawine',
      'murgang',
      'wetter',
      'intempér',
      'neige',
      'tempête',
      'inondation',
      'maltempo',
      'neve',
      'tempesta',
      'storm',
      'snow',
      'weather',
      'flood',
    ],
  ),
  (
    DisruptionCause.technical,
    [
      'technisch',
      'stellwerk',
      'fahrleitung',
      'signal',
      'fahrzeugstörung',
      'technique',
      'dérangement',
      'tecnic',
      'guasto',
      'technical',
      'fault',
    ],
  ),
  (
    DisruptionCause.accident,
    [
      'unfall',
      'unfälle',
      'personenunfall',
      'accident',
      'incidente',
      'intervention',
      'notfall',
      'urgence',
      'emergenza',
    ],
  ),
  (
    DisruptionCause.event,
    [
      'veranstaltung',
      'anlass',
      'kundgebung',
      'demonstration',
      'umzug',
      'manifestation',
      'événement',
      'manifestazione',
      'evento',
      'event',
    ],
  ),
];

/// Zeitraum einer Störung (UTC). `end` = `null` = offen.
typedef DisruptionPeriod = ({DateTime start, DateTime? end});

/// Eine Störungsmeldung für Reisende.
@immutable
final class Disruption {
  const new({
    required this.id,
    required this.title,
    this.cause = DisruptionCause.other,
    this.planned = false,
    this.severe = false,
    this.validity = const [],
    this.reason,
    this.description,
    this.consequence,
    this.recommendation,
    this.duration,
    this.lines = const [],
    this.stops = const [],
  });

  /// Liest eine gespeicherte Meldung. Wirft [FormatException].
  factory fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final title = json['title'];
    if (id is! String || title is! String) {
      throw const FormatException('Störung ohne id oder Titel');
    }
    List<String> strings(Object? v) => [
      if (v is List)
        for (final s in v)
          if (s is String) s,
    ];
    final periods = json['validity'];
    return Disruption(
      id: id,
      title: title,
      cause: DisruptionCause.fromName(json['cause'] as String?),
      planned: json['planned'] == true,
      severe: json['severe'] == true,
      validity: [
        if (periods is List)
          for (final p in periods)
            if (p is Map<String, Object?>)
              if (DateTime.tryParse(p['start'] as String? ?? '')
                  case final start?)
                (
                  start: start,
                  end: DateTime.tryParse(p['end'] as String? ?? ''),
                ),
      ],
      reason: json['reason'] as String?,
      description: json['description'] as String?,
      consequence: json['consequence'] as String?,
      recommendation: json['recommendation'] as String?,
      duration: json['duration'] as String?,
      lines: strings(json['lines']),
      stops: strings(json['stops']),
    );
  }

  final String id;

  /// Kurztext („Der Bahnverkehr im Raum Bern ist eingeschränkt.“).
  final String title;
  final DisruptionCause cause;

  /// Geplant (z. B. Bauarbeiten) statt unvorhergesehen.
  final bool planned;

  /// Schwerwiegend (SIRI-Schweregrad über „normal“).
  final bool severe;
  final List<DisruptionPeriod> validity;
  final String? reason;
  final String? description;
  final String? consequence;
  final String? recommendation;

  /// Dauer als Text der Verkehrsbetriebe.
  final String? duration;

  /// Betroffene Linien.
  final List<String> lines;

  /// Betroffene Haltestellen (Namen).
  final List<String> stops;

  /// Gilt die Einschränkung zu [time]?
  bool isActiveAt(DateTime time) =>
      validity.isEmpty ||
      validity.any(
        (p) =>
            !time.isBefore(p.start) && (p.end == null || time.isBefore(p.end!)),
      );

  /// Ist sie vollständig vorbei?
  bool isOverAt(DateTime time) =>
      validity.isNotEmpty &&
      validity.every((p) => p.end != null && !p.end!.isAfter(time));

  /// Nächster Beginn, falls sie noch nicht gilt.
  DateTime? nextStartAfter(DateTime time) {
    if (isActiveAt(time)) return null;
    final starts = [
      for (final p in validity)
        if (p.start.isAfter(time)) p.start,
    ]..sort();
    return starts.firstOrNull;
  }

  /// Ende der laufenden bzw. nächsten Einschränkung (`null` = offen).
  DateTime? endAfter(DateTime time) {
    final sorted = [...validity]..sort((a, b) => a.start.compareTo(b.start));
    for (final p in sorted) {
      if (p.end == null || p.end!.isAfter(time)) return p.end;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'cause': cause.name,
    if (planned) 'planned': true,
    if (severe) 'severe': true,
    if (validity.isNotEmpty)
      'validity': [
        for (final p in validity)
          {
            'start': p.start.toUtc().toIso8601String(),
            if (p.end != null) 'end': p.end!.toUtc().toIso8601String(),
          },
      ],
    'reason': ?reason,
    'description': ?description,
    'consequence': ?consequence,
    'recommendation': ?recommendation,
    'duration': ?duration,
    if (lines.isNotEmpty) 'lines': lines,
    if (stops.isNotEmpty) 'stops': stops,
  };

  @override
  bool operator ==(Object other) =>
      other is Disruption &&
      other.id == id &&
      other.title == title &&
      other.cause == cause &&
      other.planned == planned &&
      other.severe == severe &&
      _same(other.validity, validity) &&
      other.reason == reason &&
      other.description == description &&
      other.consequence == consequence &&
      other.recommendation == recommendation &&
      other.duration == duration &&
      _same(other.lines, lines) &&
      _same(other.stops, stops);

  @override
  int get hashCode => Object.hash(id, title, cause, Object.hashAll(validity));

  @override
  String toString() => 'Disruption($id, $title)';
}

/// Laufende zuerst, dann nach Beginn.
int compareDisruptions(Disruption a, Disruption b, DateTime now) {
  final active = (b.isActiveAt(now) ? 1 : 0) - (a.isActiveAt(now) ? 1 : 0);
  if (active != 0) return active;
  final severe = (b.severe ? 1 : 0) - (a.severe ? 1 : 0);
  if (severe != 0) return severe;
  final sa = a.nextStartAfter(now) ?? now;
  final sb = b.nextStartAfter(now) ?? now;
  return sa.compareTo(sb);
}

bool _same<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
