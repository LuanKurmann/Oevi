import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/disruptions/domain/affected_disruption.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';

/// Höchstens so viele Favoriten werden für die Störungsübersicht geladen.
const int maxFavoritesForDisruptions = 12;

/// Störungen an den Lieblingshaltestellen.
///
/// Nutzt die Tafeln (Cache: 30 s, gleichzeitige Anfragen geteilt), also
/// keine zusätzlichen API-Abfragen gegenüber der Startseite. Scheitern alle
/// Tafeln ohne Offline-Stand, gibt es einen Fehler; einzelne Ausfälle
/// werden übergangen.
final FutureProvider<Result<List<AffectedDisruption>>>
favoriteDisruptionsProvider = FutureProvider<Result<List<AffectedDisruption>>>((
  ref,
) async {
  final favorites = ref
      .watch(favoritesProvider)
      .take(maxFavoritesForDisruptions)
      .toList();
  if (favorites.isEmpty) return const Result.ok([]);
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
  return Result.ok(collectDisruptions(boards, ref.read(clockProvider)()));
});

/// Anzahl der gerade geltenden Störungen an Lieblingshaltestellen (für die
/// Zahl am Tab).
final activeDisruptionCountProvider = Provider<int>((ref) {
  final now = ref.read(clockProvider)().toUtc();
  final list = ref.watch(favoriteDisruptionsProvider).value?.valueOrNull;
  return list?.where((a) => a.disruption.isActiveAt(now)).length ?? 0;
});
