import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/stops/domain/mode_refinement.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => SharedPrefsFavoritesRepository(ref.watch(sharedPreferencesProvider)),
);

/// Favoriten in der gewählten Reihenfolge.
final favoritesProvider = NotifierProvider<FavoritesController, List<Favorite>>(
  FavoritesController.new,
);

/// Ist die Haltestelle mit dieser Kennung ein Favorit?
final ProviderFamily<bool, String> isFavoriteProvider =
    Provider.family<bool, String>(
      (ref, stopId) => ref.watch(favoritesProvider).any((f) => f.id == stopId),
    );

class FavoritesController extends Notifier<List<Favorite>> {
  @override
  List<Favorite> build() => ref.watch(favoritesRepositoryProvider).load();

  /// Fügt [stop] am Ende hinzu (doppelt wird ignoriert).
  Future<void> add(Stop stop, {DepartureFilter filter = DepartureFilter.none}) {
    if (state.any((f) => f.id == stop.id)) return Future.value();
    return _set([...state, Favorite(stop: stop, filter: filter)]);
  }

  /// Setzt einen zuvor entfernten Favoriten wieder an seine Stelle.
  Future<void> restore(Favorite favorite, int index) {
    if (state.any((f) => f.id == favorite.id)) return Future.value();
    final list = List.of(state)..insert(index.clamp(0, state.length), favorite);
    return _set(list);
  }

  /// Entfernt den Favoriten und liefert ihn samt Position (für „Rückgängig“).
  Future<(Favorite, int)?> remove(String stopId) async {
    final index = state.indexWhere((f) => f.id == stopId);
    if (index < 0) return null;
    final removed = state[index];
    await _set([...state]..removeAt(index));
    return (removed, index);
  }

  /// Ersetzt den Favoriten mit gleicher Kennung.
  Future<void> update(Favorite favorite) => _set([
    for (final f in state)
      if (f.id == favorite.id) favorite else f,
  ]);

  /// Ergänzt die Verkehrsmittel der Haltestelle [stopId] mit denen aus
  /// ihren Abfahrten (siehe `refineModes`). Speichert nur bei Änderung.
  Future<void> learnModes(String stopId, Iterable<TransitMode> seen) async {
    final favorite = state.where((f) => f.id == stopId).firstOrNull;
    if (favorite == null) return;
    final modes = refineModes(favorite.stop.modes, seen);
    if (listEquals(modes, favorite.stop.modes)) return;
    await update(favorite.copyWith(stop: withModes(favorite.stop, modes)));
  }

  /// Verschiebt den Favoriten an [from] auf Position [to].
  Future<void> reorder(int from, int to) => _set(moveFavorite(state, from, to));

  Future<void> _set(List<Favorite> favorites) {
    state = List.unmodifiable(favorites);
    return ref.read(favoritesRepositoryProvider).save(state);
  }
}
