import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/disruptions/domain/affected_disruption.dart';
import 'package:oevi/features/disruptions/domain/resolved_disruptions.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';

/// Höchstens so viele Favoriten werden für die Störungsübersicht geladen.
const int maxFavoritesForDisruptions = 12;

/// Störungen an den Lieblingshaltestellen.
///
/// Nutzt die Tafeln (Cache: 30 s, gleichzeitige Anfragen geteilt), also
/// keine zusätzlichen API-Abfragen gegenüber der Startseite. Scheitern alle
/// Tafeln ohne Offline-Stand, gibt es einen Fehler; einzelne Ausfälle
/// werden übergangen.
final FutureProvider<Result<FavoriteDisruptions>> favoriteDisruptionsProvider =
    FutureProvider<Result<FavoriteDisruptions>>((ref) async {
      final all = ref.watch(favoritesProvider);
      final favorites = all.take(maxFavoritesForDisruptions).toList();
      if (favorites.isEmpty) {
        return const Result.ok((items: [], complete: true));
      }
      final repository = ref.watch(departureRepositoryProvider);
      final results = await Future.wait([
        for (final f in favorites) repository.load(f.id),
      ]);
      final boards = <(Favorite, DepartureBoard)>[];
      Failure? failure;
      for (final (i, r) in results.indexed) {
        switch (r) {
          case Ok(:final value):
            boards.add((favorites[i], value));
          case Err(failure: final f):
            failure ??= f;
        }
      }
      if (boards.isEmpty && failure != null) return Result.err(failure);
      return Result.ok((
        items: collectDisruptions(boards, ref.read(clockProvider)()),
        complete:
            failure == null &&
            all.length == favorites.length &&
            boards.every((b) => !b.$2.isStale),
      ));
    });

/// Anzahl der gerade geltenden Störungen an Lieblingshaltestellen (für die
/// Zahl am Tab).
final activeDisruptionCountProvider = Provider<int>((ref) {
  final now = ref.read(clockProvider)().toUtc();
  final list = ref.watch(favoriteDisruptionsProvider).value?.valueOrNull?.items;
  return list?.where((a) => a.disruption.isActiveAt(now)).length ?? 0;
});

final disruptionMemoryStoreProvider = Provider<DisruptionMemoryStore>(
  (ref) =>
      SharedPrefsDisruptionMemoryStore(ref.watch(sharedPreferencesProvider)),
);

/// Kürzlich behobene Störungen an Lieblingshaltestellen (neueste zuerst).
final resolvedDisruptionsProvider =
    NotifierProvider<ResolvedDisruptions, List<ResolvedDisruption>>(
      ResolvedDisruptions.new,
    );

/// Merkt sich laufende Störungen und erkennt, wann sie verschwinden.
class ResolvedDisruptions extends Notifier<List<ResolvedDisruption>> {
  late DisruptionMemory _memory;

  @override
  List<ResolvedDisruption> build() {
    _memory = ref.watch(disruptionMemoryStoreProvider).load();
    final now = ref.read(clockProvider)().toUtc();
    return [
      for (final r in _memory.resolved)
        if (now.difference(r.resolvedAt) < resolvedVisibleFor) r,
    ];
  }

  /// Gleicht mit dem neuesten Stand ab – nur, wenn er vollständig ist.
  Future<void> observe(FavoriteDisruptions current) async {
    if (!current.complete) return;
    final favoriteIds = {for (final f in ref.read(favoritesProvider)) f.id};
    final next = rememberDisruptions(
      _memory,
      current.items,
      favoriteIds,
      ref.read(clockProvider)(),
    );
    _memory = next;
    state = next.resolved;
    await ref.read(disruptionMemoryStoreProvider).save(next);
  }

  /// Blendet eine behobene Störung aus.
  Future<void> dismiss(String id) async {
    _memory = (
      seen: _memory.seen,
      resolved: [
        for (final r in _memory.resolved)
          if (r.disruption.id != id) r,
      ],
    );
    state = _memory.resolved;
    await ref.read(disruptionMemoryStoreProvider).save(_memory);
  }
}
