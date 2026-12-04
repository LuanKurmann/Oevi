import 'package:meta/meta.dart';
import 'package:oevi/features/disruptions/domain/affected_disruption.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';

/// So lange zeigt Övi eine behobene Störung.
const Duration resolvedVisibleFor = Duration(hours: 12);

/// Eine Störung, die Övi laufen sah und die inzwischen verschwunden ist.
@immutable
final class ResolvedDisruption {
  const new({
    required this.disruption,
    required this.resolvedAt,
    this.favoriteIds = const [],
  });

  /// Liest einen gespeicherten Eintrag. Wirft [FormatException].
  factory fromJson(Map<String, Object?> json) {
    final d = json['disruption'];
    final at = DateTime.tryParse(json['at'] as String? ?? '');
    if (d is! Map<String, Object?> || at == null) {
      throw const FormatException('Behobene Störung unvollständig');
    }
    final ids = json['favorites'];
    return ResolvedDisruption(
      disruption: Disruption.fromJson(d),
      resolvedAt: at,
      favoriteIds: [
        if (ids is List)
          for (final id in ids)
            if (id is String) id,
      ],
    );
  }

  final Disruption disruption;

  /// Wann Övi das Verschwinden bemerkt hat (UTC).
  final DateTime resolvedAt;

  /// Betroffene Favoriten (Kennungen).
  final List<String> favoriteIds;

  Map<String, Object?> toJson() => {
    'disruption': disruption.toJson(),
    'at': resolvedAt.toUtc().toIso8601String(),
    'favorites': favoriteIds,
  };

  @override
  bool operator ==(Object other) =>
      other is ResolvedDisruption &&
      other.disruption == disruption &&
      other.resolvedAt == resolvedAt;

  @override
  int get hashCode => Object.hash(disruption, resolvedAt);
}

/// Was Övi sich merkt: gerade laufende Störungen (mit betroffenen
/// Favoriten) und kürzlich behobene.
typedef DisruptionMemory = ({
  List<ResolvedDisruption> seen,
  List<ResolvedDisruption> resolved,
});

/// Vergleicht die Störungen von vorher ([memory]) mit den aktuellen.
///
/// Behoben ist eine Störung, die beim letzten Mal **lief** und jetzt fehlt,
/// solange noch einer ihrer Favoriten existiert ([favoriteIds]). Geplante,
/// die nie begonnen haben, gelten nicht als behoben. Taucht eine behobene
/// wieder auf, verschwindet sie aus „Behoben“. Behobene älter als
/// [resolvedVisibleFor] fallen weg.
DisruptionMemory rememberDisruptions(
  DisruptionMemory memory,
  List<AffectedDisruption> current,
  Set<String> favoriteIds,
  DateTime now,
) {
  final utc = now.toUtc();
  final currentIds = {for (final a in current) a.disruption.id};
  final newlyResolved = [
    for (final s in memory.seen)
      if (!currentIds.contains(s.disruption.id) &&
          s.favoriteIds.any(favoriteIds.contains))
        ResolvedDisruption(
          disruption: s.disruption,
          resolvedAt: utc,
          favoriteIds: [
            for (final id in s.favoriteIds)
              if (favoriteIds.contains(id)) id,
          ],
        ),
  ];
  final resolved = [
    ...newlyResolved,
    for (final r in memory.resolved)
      if (!currentIds.contains(r.disruption.id) &&
          !newlyResolved.any((n) => n.disruption.id == r.disruption.id) &&
          utc.difference(r.resolvedAt) < resolvedVisibleFor)
        r,
  ];
  return (
    seen: [
      for (final a in current)
        if (a.disruption.isActiveAt(utc))
          ResolvedDisruption(
            disruption: a.disruption,
            resolvedAt: utc,
            favoriteIds: [for (final f in a.favorites) f.id],
          ),
    ],
    resolved: resolved,
  );
}

/// Speicher für [DisruptionMemory] (nur lokal).
abstract interface class DisruptionMemoryStore {
  DisruptionMemory load();
  Future<void> save(DisruptionMemory memory);
}
