import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure_repository.dart';
import 'package:oevi/features/nearby/application/nearby_controller.dart';
import 'package:oevi/features/nearby/data/platform_location_source.dart';
import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/nearby/domain/nearby_state.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/domain/transit_gateway.dart';

import '../../helpers/fake_location.dart';

/// Fahrplan, der je Umkreis eine feste Antwort gibt.
class _NearGateway implements TransitGateway {
  new(this.byRadius);
  final Map<int, Result<List<Stop>>> byRadius;
  final List<(GeoPoint, int)> calls = [];

  @override
  Future<Result<List<Stop>>> stopsNear(
    GeoPoint position, {
    int radiusMeters = 1000,
  }) async {
    calls.add((position, radiusMeters));
    return byRadius[radiusMeters] ?? const Result.ok([]);
  }

  @override
  Future<Result<List<Stop>>> searchStops(String query) async =>
      const Result.ok([]);

  @override
  Future<Result<StopDepartures>> departures(String stopId) async =>
      const Result.ok((departures: [], disruptions: []));
}

const _bellevue = Stop(
  id: 'b',
  name: 'Zürich, Bellevue',
  latitude: 47.36709,
  longitude: 8.54512,
);
const _central = Stop(
  id: 'c',
  name: 'Zürich, Central',
  latitude: 47.37691,
  longitude: 8.54404,
);

void main() {
  late FakeLocationSource location;
  late _NearGateway gateway;
  late ProviderContainer container;

  ProviderContainer create() {
    final c = ProviderContainer(
      overrides: [
        locationSourceProvider.overrideWithValue(location),
        transitGatewayProvider.overrideWithValue(gateway),
      ],
    );
    addTearDown(c.dispose);
    // autoDispose: lebt nur mit einem Zuhörer.
    c.listen(nearbyProvider, (_, _) {});
    return c;
  }

  Future<NearbyState> settled() async {
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return container.read<NearbyState>(nearbyProvider);
  }

  setUp(() {
    location = FakeLocationSource();
    gateway = _NearGateway({
      1000: const Result.ok([_bellevue, _central]),
    });
  });

  test('ohne Erlaubnis: zuerst die Erklärung, nichts wird abgefragt', () async {
    container = create();
    expect(container.read(nearbyProvider), isA<NearbyChecking>());
    expect(await settled(), isA<NearbyIntro>());
    expect(location.positions, 0);
    expect(gateway.calls, isEmpty);
  });

  test('Einwilligung → Standort → nach Entfernung sortierte Treffer', () async {
    container = create();
    await settled();
    await container.read(nearbyProvider.notifier).enable();
    final state = await settled() as NearbyLoaded;
    expect(location.requests, 1);
    expect(state.stops.map((s) => s.stop.name), [
      'Zürich, Central',
      'Zürich, Bellevue',
    ]);
    expect(state.radiusMeters, 1000);
    expect(state.approximate, isFalse);
    expect(gateway.calls.single, (zurichHb, 1000));
  });

  test('Erlaubnis besteht schon → sucht sofort', () async {
    location.status = LocationPermission.approximate;
    container = create();
    final state = await settled() as NearbyLoaded;
    expect(state.approximate, isTrue);
    expect(location.requests, 0);
  });

  test('nichts im Umkreis → zweiter Versuch mit 5 km', () async {
    location.status = LocationPermission.granted;
    gateway = _NearGateway({
      5000: const Result.ok([_bellevue]),
    });
    container = create();
    final state = await settled() as NearbyLoaded;
    expect(gateway.calls.map((c) => c.$2), [1000, 5000]);
    expect(state.radiusMeters, 5000);
    expect(state.stops.single.stop, _bellevue);
  });

  test('auch mit 5 km nichts → leer', () async {
    location.status = LocationPermission.granted;
    gateway = _NearGateway({});
    container = create();
    final state = await settled() as NearbyLoaded;
    expect(state.stops, isEmpty);
  });

  test('Fahrplanfehler', () async {
    location.status = LocationPermission.granted;
    gateway = _NearGateway({1000: const Result.err(Failure.offline)});
    container = create();
    expect((await settled() as NearbyFailed).failure, Failure.offline);
  });

  test('abgelehnt bzw. dauerhaft abgelehnt', () async {
    location.afterRequest = LocationPermission.denied;
    container = create();
    await settled();
    await container.read(nearbyProvider.notifier).enable();
    expect(
      (await settled() as NearbyLocationProblem).problem,
      LocationProblem.permissionDenied,
    );

    location.afterRequest = LocationPermission.deniedForever;
    await container.read(nearbyProvider.notifier).enable();
    expect(
      (await settled() as NearbyLocationProblem).problem,
      LocationProblem.permissionDeniedForever,
    );
  });

  test('beim Öffnen schon dauerhaft abgelehnt → Einstellungen', () async {
    location.status = LocationPermission.deniedForever;
    container = create();
    final state = await settled() as NearbyLocationProblem;
    expect(state.problem, LocationProblem.permissionDeniedForever);
    await container.read(nearbyProvider.notifier).openSettings(state.problem);
    expect(location.openedSettings, [LocationProblem.permissionDeniedForever]);
  });

  test('Standort nicht verfügbar, danach erneut versuchen', () async {
    location
      ..status = LocationPermission.granted
      ..problem = LocationProblem.serviceDisabled;
    container = create();
    expect(
      (await settled() as NearbyLocationProblem).problem,
      LocationProblem.serviceDisabled,
    );
    location.problem = null;
    await container.read(nearbyProvider.notifier).refresh();
    expect(await settled(), isA<NearbyLoaded>());
  });

  test('Standardquelle ist der Plattformkanal', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(locationSourceProvider), isA<PlatformLocationSource>());
  });

  test('nach dem Schliessen wird nichts mehr gesetzt', () async {
    location.status = LocationPermission.granted;
    container = ProviderContainer(
      overrides: [
        locationSourceProvider.overrideWithValue(location),
        transitGatewayProvider.overrideWithValue(gateway),
      ],
    );
    final sub = container.listen(nearbyProvider, (_, _) {});
    final controller = container.read(nearbyProvider.notifier);
    sub.close();
    await Future<void>.delayed(Duration.zero);
    // Läuft ins Leere, ohne Fehler.
    await controller.enable();
    await controller.check();
    container.dispose();
  });
}
