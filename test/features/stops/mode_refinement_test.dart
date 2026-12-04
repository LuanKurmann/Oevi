import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_repository.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/stops/application/stop_providers.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/mode_refinement.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:oevi/features/transit/domain/transit_gateway.dart';

import '../../helpers/pump_app.dart';

const TransitMode _c = TransitMode.cablecar;
const TransitMode _cog = TransitMode.cogwheel;
const TransitMode _fun = TransitMode.funicular;
const TransitMode _ship = TransitMode.ship;

void main() {
  group('refineModes', () {
    test('Luftseilbahn aus der Suche wird zur Zahnradbahn', () {
      // Vitznau: Suche meldet Luftseilbahn + Schiff, Abfahrten Zahnradbahn.
      expect(refineModes([_c, _ship], [_ship, _cog, _ship]), [_cog, _ship]);
      expect(refineModes([_c], [_fun]), [_fun]);
      expect(refineModes([_c], [_fun, _cog]), [_cog, _fun]);
    });

    test('echte Luftseilbahn bleibt, Neues kommt hinten dazu', () {
      expect(refineModes([_c], [_c, _cog]), [_c, _cog]);
      expect(
        refineModes(
          [TransitMode.train],
          [TransitMode.sbahn, TransitMode.train, TransitMode.other],
        ),
        [TransitMode.train, TransitMode.sbahn],
      );
      expect(refineModes([_c, _cog], [_cog]), [_cog]);
    });

    test('ohne Abfahrten oder nur „Anderes“ unverändert', () {
      expect(refineModes([_c], const []), [_c]);
      expect(refineModes([_c], [TransitMode.other]), [_c]);
      expect(refineModes(const [], [_ship]), [_ship]);
    });

    test('withModes behält alles andere', () {
      const stop = Stop(id: 'a', name: 'A', latitude: 1, longitude: 2);
      expect(
        withModes(stop, [_ship]),
        const Stop(
          id: 'a',
          name: 'A',
          latitude: 1,
          longitude: 2,
          modes: [_ship],
        ),
      );
    });
  });

  testWidgets('Favorit und Verlauf lernen die Zahnradbahn von der Tafel', (
    tester,
  ) async {
    const gornergrat = Stop(
      id: 'ch:1:sloid:1690',
      name: 'Zermatt GGB',
      modes: [_c],
    );
    final container = await pumpOeviApp(
      tester,
      prefs: {
        ...favoritePrefs([const Favorite(stop: gornergrat)]),
        SharedPrefsRecentStopsRepository.key:
            '[{"id":"ch:1:sloid:1690","name":"Zermatt GGB",'
            ' "modes":["cablecar"]}, {"id":"x","name":"Anderswo"}]',
      },
      overrides: [transitGatewayProvider.overrideWithValue(_Cogwheel())],
    );
    expect(container.read(favoritesProvider).single.stop.modes, [_cog]);
    expect(container.read(recentStopsProvider).first.modes, [_cog]);
    expect(container.read(recentStopsProvider).last.modes, isEmpty);
    // Gespeichert und nicht unnötig neu geschrieben.
    await container.read(favoritesProvider.notifier).learnModes(gornergrat.id, [
      _cog,
    ]);
    await container.read(favoritesProvider.notifier).learnModes('fehlt', [
      _cog,
    ]);
    await container.read(recentStopsProvider.notifier).learnModes('fehlt', [
      _cog,
    ]);
    await container.read(recentStopsProvider.notifier).learnModes(
      gornergrat.id,
      [_cog],
    );
    expect(container.read(favoritesProvider).single.stop.modes, [_cog]);
  });
}

class _Cogwheel implements TransitGateway {
  @override
  Future<Result<StopDepartures>> departures(String stopId) async => Result.ok((
    departures: [
      Departure(
        id: '1',
        line: 'CC',
        mode: _cog,
        destination: 'Gornergrat',
        plannedTime: fixedNow.toUtc().add(const Duration(minutes: 9)),
      ),
    ],
    disruptions: const [],
  ));

  @override
  Future<Result<List<Stop>>> searchStops(String query) async =>
      const Result.ok([]);

  @override
  Future<Result<List<Stop>>> stopsNear(
    GeoPoint position, {
    int radiusMeters = 1000,
  }) async => const Result.ok([]);
}
