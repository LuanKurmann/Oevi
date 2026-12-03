import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  test('leerer Speicher → leere Listen', () async {
    final p = await _prefs();
    expect(SharedPrefsFavoritesRepository(p).load(), isEmpty);
    expect(SharedPrefsRecentStopsRepository(p).load(), isEmpty);
    expect(SharedPrefsDepartureCache(p).read('x'), isNull);
  });

  test('kaputte Daten werden übersprungen statt abzustürzen', () async {
    final p = await _prefs({
      SharedPrefsFavoritesRepository.key:
          '[{"stop":{"id":"a","name":"A"}}, {"kaputt":1}, 3]',
      SharedPrefsRecentStopsRepository.key: '{nicht json',
      'departures.cache.v1.x': '{"stop":"x"}',
    });
    expect(SharedPrefsFavoritesRepository(p).load().single.stop.id, 'a');
    expect(SharedPrefsRecentStopsRepository(p).load(), isEmpty);
    expect(SharedPrefsDepartureCache(p).read('x'), isNull);

    final p2 = await _prefs({SharedPrefsRecentStopsRepository.key: '{"a":1}'});
    expect(SharedPrefsRecentStopsRepository(p2).load(), isEmpty);
  });

  test('Verlauf und Favoriten speichern', () async {
    final p = await _prefs();
    await SharedPrefsRecentStopsRepository(p)
        .save(const [Stop(id: '1', name: 'Bern')]);
    expect(SharedPrefsRecentStopsRepository(p).load().single.name, 'Bern');
    await SharedPrefsFavoritesRepository(p).save(const [
      Favorite(
        stop: Stop(id: '1', name: 'Bern'),
      ),
    ]);
    expect(SharedPrefsFavoritesRepository(p).load().single.id, '1');
  });

  test('Offline-Speicher behält nur die neuesten Tafeln', () async {
    final p = await _prefs();
    final cache = SharedPrefsDepartureCache(p, maxBoards: 2);
    DepartureBoard board(String id) => DepartureBoard(
      stopId: id,
      departures: const [],
      fetchedAt: DateTime.utc(2026),
    );
    await cache.write(board('a'));
    await cache.write(board('b'));
    await cache.write(board('a'));
    await cache.write(board('c'));
    expect(cache.read('a'), board('a'));
    expect(cache.read('c'), board('c'));
    expect(cache.read('b'), isNull);
  });
}
