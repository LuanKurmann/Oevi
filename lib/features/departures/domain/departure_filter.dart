import 'package:meta/meta.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/stops/domain/stop.dart';

/// Filter für eine Abfahrtstafel: Verkehrsmittel und Linien. Leere Mengen
/// bedeuten „alle“.
@immutable
final class DepartureFilter {
  const new({this.modes = const {}, this.lines = const {}});

  factory fromJson(Map<String, Object?> json) => DepartureFilter(
    modes: {
      for (final m in json['modes'] as List? ?? const [])
        TransitMode.fromName(m as String?),
    },
    lines: {for (final l in json['lines'] as List? ?? const []) l as String},
  );

  static const none = DepartureFilter();

  final Set<TransitMode> modes;
  final Set<String> lines;

  bool get isActive => modes.isNotEmpty || lines.isNotEmpty;

  bool matches(Departure d) =>
      (modes.isEmpty || modes.contains(d.mode)) &&
      (lines.isEmpty || lines.contains(d.line));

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
  );

  /// Schaltet [line] ein bzw. aus.
  DepartureFilter toggleLine(String line) => DepartureFilter(
    modes: modes,
    lines: lines.contains(line)
        ? (Set.of(lines)..remove(line))
        : {...lines, line},
  );

  Map<String, Object?> toJson() => {
    if (modes.isNotEmpty) 'modes': [for (final m in modes) m.name]..sort(),
    if (lines.isNotEmpty) 'lines': lines.toList()..sort(),
  };

  @override
  bool operator ==(Object other) =>
      other is DepartureFilter &&
      other.modes.length == modes.length &&
      other.modes.containsAll(modes) &&
      other.lines.length == lines.length &&
      other.lines.containsAll(lines);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(modes),
    Object.hashAllUnordered(lines),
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
