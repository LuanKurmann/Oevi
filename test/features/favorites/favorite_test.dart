import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _a = Stop(id: 'a', name: 'Bern', modes: [TransitMode.tram]);
const _b = Stop(id: 'b', name: 'Basel SBB');
const _c = Stop(id: 'c', name: 'Chur');

Future<ProviderContainer> _container([
  Map<String, Object> prefs = const {},
]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final c = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('Favorite', () {
    const fav = Favorite(
      stop: _a,
      label: 'Zuhause',
      emoji: '🏠',
      filter: DepartureFilter(modes: {TransitMode.tram}),
    );

    test('Titel: eigener Name oder Haltestelle', () {
      expect(fav.title, 'Zuhause');
      expect(fav.hasCustomLabel, isTrue);
      const plain = Favorite(stop: _a, label: '  ');
      expect(plain.title, 'Bern');
      expect(plain.hasCustomLabel, isFalse);
      expect(fav.id, 'a');
      expect(fav.toString(), 'Favorite(a, Zuhause)');
    });

    test('JSON hin und zurück', () {
      expect(Favorite.fromJson(fav.toJson()), fav);
      expect(Favorite.fromJson(fav.toJson()).hashCode, fav.hashCode);
      const bare = Favorite(stop: _b);
      expect(bare.toJson().keys, ['stop']);
      expect(Favorite.fromJson(bare.toJson()), bare);
      expect(
        () => Favorite.fromJson(const {'label': 'x'}),
        throwsFormatException,
      );
    });

    test('copyWith setzt, behält oder löscht', () {
      expect(fav.copyWith().label, 'Zuhause');
      expect(fav.copyWith(label: 'Büro').label, 'Büro');
      expect(fav.copyWith(clearLabel: true).label, isNull);
      expect(fav.copyWith(clearEmoji: true).emoji, isNull);
      expect(fav.copyWith(emoji: '💼').emoji, '💼');
      expect(
        fav.copyWith(filter: DepartureFilter.none).filter,
        DepartureFilter.none,
      );
    });

    test('verschieben', () {
      const list = [Favorite(stop: _a), Favorite(stop: _b), Favorite(stop: _c)];
      String ids(List<Favorite> l) => l.map((f) => f.id).join();
      expect(ids(moveFavorite(list, 0, 2)), 'bca');
      expect(ids(moveFavorite(list, 2, 0)), 'cab');
      expect(ids(moveFavorite(list, 1, 9)), 'acb');
      expect(ids(moveFavorite(list, 5, 0)), 'abc');
    });
  });

  group('FavoritesController', () {
    test('hinzufügen, doppelt ignorieren, speichern', () async {
      final c = await _container();
      final ctrl = c.read(favoritesProvider.notifier);
      await ctrl.add(_a);
      await ctrl.add(_a);
      await ctrl.add(_b, filter: const DepartureFilter(lines: {'S1'}));
      expect(c.read(favoritesProvider).map((f) => f.id), ['a', 'b']);
      expect(c.read(isFavoriteProvider('a')), isTrue);
      expect(c.read(isFavoriteProvider('z')), isFalse);

      // Neu geladen aus dem Speicher.
      final sp = await SharedPreferences.getInstance();
      final reloaded = SharedPrefsFavoritesRepository(sp).load();
      expect(reloaded.map((f) => f.id), ['a', 'b']);
      expect(reloaded.last.filter.lines, {'S1'});
    });

    test('entfernen und rückgängig an alter Stelle', () async {
      final c = await _container();
      final ctrl = c.read(favoritesProvider.notifier);
      for (final s in [_a, _b, _c]) {
        await ctrl.add(s);
      }
      final removed = await ctrl.remove('b');
      expect(c.read(favoritesProvider).map((f) => f.id), ['a', 'c']);
      expect(await ctrl.remove('zzz'), isNull);
      await ctrl.restore(removed!.$1, removed.$2);
      await ctrl.restore(removed.$1, removed.$2);
      expect(c.read(favoritesProvider).map((f) => f.id), ['a', 'b', 'c']);
    });

    test('bearbeiten und sortieren', () async {
      final c = await _container();
      final ctrl = c.read(favoritesProvider.notifier);
      for (final s in [_a, _b, _c]) {
        await ctrl.add(s);
      }
      await ctrl.update(c.read(favoritesProvider)[1].copyWith(label: 'Büro'));
      expect(c.read(favoritesProvider)[1].title, 'Büro');
      await ctrl.reorder(0, 2);
      expect(c.read(favoritesProvider).map((f) => f.id), ['b', 'c', 'a']);
    });
  });
}
