import 'package:meta/meta.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/stops/domain/stop.dart';

/// Filter für eine Abfahrtstafel: Verkehrsmittel, Linien und Richtungen.
/// Leere Mengen bedeuten „alle“.
@immutable
final class DepartureFilter {
  const new({
    this.modes = const {},
    this.lines = const {},
    this.directions = const {},
  });

  factory fromJson(Map<String, Object?> json) => DepartureFilter(
    modes: {
      for (final m in json['modes'] as List? ?? const [])
        TransitMode.fromName(m as String?),
    },
    lines: {for (final l in json['lines'] as List? ?? const []) l as String},
    directions: {
      for (final d in json['directions'] as List? ?? const []) d as String,
    },
  );

  static const none = DepartureFilter();

  final Set<TransitMode> modes;
  final Set<String> lines;

  /// Linie und Richtung ([Departure.directionKey]), z. B. nur „17 Richtung
  /// Bern“ und „6 Richtung Worb“.
  final Set<String> directions;

  bool get isActive =>
      modes.isNotEmpty || lines.isNotEmpty || directions.isNotEmpty;

  bool matches(Departure d) =>
      (modes.isEmpty || modes.contains(d.mode)) &&
      (lines.isEmpty || lines.contains(d.line)) &&
      (directions.isEmpty || directions.contains(d.directionKey));

  List<Departure> apply(Iterable<Departure> departures) => [
    for (final d in departures)
      if (matches(d)) d,
  ];

  /// Schaltet [mode] ein bzw. aus.
  DepartureFilter toggleMode(TransitMode mode) => DepartureFilter(
    modes: modes.contains(mode)
        ? (Set.of(modes)..remove(mode))
        : {...modes, mode},
    lines: lines,
    directions: directions,
  );

  /// Schaltet [line] ein bzw. aus.
  DepartureFilter toggleLine(String line) => DepartureFilter(
    modes: modes,
    lines: lines.contains(line)
        ? (Set.of(lines)..remove(line))
        : {...lines, line},
    directions: directions,
  );

  /// Schaltet die Richtung [key] ([Departure.directionKey]) ein bzw. aus.
  DepartureFilter toggleDirection(String key) => DepartureFilter(
    modes: modes,
    lines: lines,
    directions: directions.contains(key)
        ? (Set.of(directions)..remove(key))
        : {...directions, key},
  );

  /// Ohne Richtungsauswahl (Verkehrsmittel und Linien bleiben).
  DepartureFilter withoutDirections() =>
      DepartureFilter(modes: modes, lines: lines);

  Map<String, Object?> toJson() => {
    if (modes.isNotEmpty) 'modes': [for (final m in modes) m.name]..sort(),
    if (lines.isNotEmpty) 'lines': lines.toList()..sort(),
    if (directions.isNotEmpty) 'directions': directions.toList()..sort(),
  };

  @override
  bool operator ==(Object other) =>
      other is DepartureFilter &&
      other.modes.length == modes.length &&
      other.modes.containsAll(modes) &&
      other.lines.length == lines.length &&
      other.lines.containsAll(lines) &&
      other.directions.length == directions.length &&
      other.directions.containsAll(directions);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(modes),
    Object.hashAllUnordered(lines),
    Object.hashAllUnordered(directions),
  );
}

/// Verkehrsmittel auf der Tafel in fester Reihenfolge.
List<TransitMode> modesOf(Iterable<Departure> departures) {
  final present = {for (final d in departures) d.mode};
  return [
    for (final m in TransitMode.values)
      if (present.contains(m)) m,
  ];
}

/// Eine Richtung einer Linie, wie sie auf der Tafel vorkommt.
@immutable
final class LineDirection {
  const new({
    required this.key,
    required this.line,
    required this.mode,
    required this.destinations,
  });

  /// [Departure.directionKey].
  final String key;
  final String line;
  final TransitMode mode;

  /// Ziele in dieser Richtung, häufigstes zuerst (z. B. „Bern Bahnhof“).
  final List<String> destinations;
}

/// Alle Richtungen der Tafel: nach Verkehrsmittel, dann Linie (natürlich
/// sortiert: 6 vor 17 vor S3), dann Richtung.
List<LineDirection> directionsOf(Iterable<Departure> departures) {
  final groups = <String, List<Departure>>{};
  for (final d in departures) {
    (groups[d.directionKey] ??= []).add(d);
  }
  final result = [
    for (final MapEntry(:key, value: list) in groups.entries)
      LineDirection(
        key: key,
        line: list.first.line,
        mode: list.first.mode,
        destinations: _byFrequency(list.map((d) => d.destination)),
      ),
  ];
  return result..sort((a, b) {
    final byMode = a.mode.index.compareTo(b.mode.index);
    if (byMode != 0) return byMode;
    final byLine = compareLineNames(a.line, b.line);
    return byLine != 0 ? byLine : a.key.compareTo(b.key);
  });
}

/// Ziele nach Häufigkeit. Schreibvarianten („Bern Bahnhof“ und „Bern,
/// Bahnhof“ – die API wechselt sie je nach Fahrplanstand) zählen als ein
/// Ziel; gezeigt wird die häufigste Schreibweise.
List<String> _byFrequency(Iterable<String> names) {
  final spellings = <String, Map<String, int>>{};
  for (final n in names) {
    if (n.trim().isEmpty) continue;
    final variants = spellings[_normalized(n)] ??= {};
    variants[n] = (variants[n] ?? 0) + 1;
  }
  int total(Map<String, int> v) => v.values.fold(0, (a, b) => a + b);
  String best(Map<String, int> v) =>
      v.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  final groups = spellings.values.toList()
    ..sort((a, b) => total(b).compareTo(total(a)));
  return [for (final g in groups) best(g)];
}

String _normalized(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r'[,.\-]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Vergleicht Liniennamen natürlich: `6` < `17` < `IC 1` < `S3`.
int compareLineNames(String a, String b) {
  final na = int.tryParse(a);
  final nb = int.tryParse(b);
  if (na != null && nb != null) return na.compareTo(nb);
  if (na != null) return -1;
  if (nb != null) return 1;
  return a.compareTo(b);
}
