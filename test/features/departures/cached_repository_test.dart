import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/config/app_config.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/application/departure_board_controller.dart';
import 'package:oevi/features/departures/data/cached_departure_repository.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/departures/domain/departure_repository.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/stops/application/stop_providers.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';
import 'package:oevi/features/transit/data/ojp_transit_gateway.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'departure_test.dart' show dep;

class _Source implements DepartureSource {
  Result<List<Departure>> next = Result.ok([dep()]);
  int calls = 0;

  @override
  Future<Result<StopDepartures>> departures(String stopId) async {
    calls++;
    await Future<void>.delayed(Duration.zero);
    return next.map((list) => (departures: list, disruptions: disruptions));
  }

  List<Disruption> disruptions = const [];
}

class _Cache implements DepartureCache {
  final Map<String, DepartureBoard> boards = {};

  @override
  DepartureBoard? read(String stopId) => boards[stopId];

  @override
  Future<void> write(DepartureBoard board) async =>
      boards[board.stopId] = board;
}

void main() {
  var now = DateTime.utc(2026, 7, 14, 8);
  late _Source source;
  late _Cache cache;
  late CachedDepartureRepository repo;

  setUp(() {
    now = DateTime.utc(2026, 7, 14, 8);
    source = _Source();
    cache = _Cache();
    repo = CachedDepartureRepository(
      source: source,
      cache: cache,
      clock: () => now,
    );
  });

  test('frische Tafel aus dem Speicher, danach neu', () async {
    final first = await repo.load('1');
    expect(first.valueOrNull!.departures, hasLength(1));
    expect(cache.read('1'), isNotNull);
    now = now.add(const Duration(seconds: 10));
    await repo.load('1');
    expect(source.calls, 1);
    await repo.load('1', force: true);
    expect(source.calls, 2);
    now = now.add(const Duration(seconds: 31));
    await repo.load('1');
    expect(source.calls, 3);
  });

  test('gleichzeitige Anfragen teilen sich eine Abfrage', () async {
    final results = await Future.wait([repo.load('1'), repo.load('1')]);
    expect(source.calls, 1);
    expect(results[0], results[1]);
    await repo.load('1', force: true);
    expect(source.calls, 2, reason: 'nach Abschluss wieder frei');
  });

  test('Fehler ohne Offline-Stand bleibt ein Fehler', () async {
    source.next = const Result.err(Failure.offline);
    expect((await repo.load('1')).failureOrNull, Failure.offline);
    expect(repo.peek('1'), isNull);
  });

  test('Fehler mit Offline-Stand zeigt den letzten Stand', () async {
    await repo.load('1');
    source.next = const Result.err(Failure.serviceUnavailable);
    now = now.add(const Duration(minutes: 1));
    final board = (await repo.load('1')).valueOrNull!;
    expect(board.isStale, isTrue);
    expect(board.staleBecause, Failure.serviceUnavailable);
    expect(board.departures, hasLength(1));

    // Auch aus dem Gerätespeicher (z. B. nach Neustart).
    final fresh = CachedDepartureRepository(
      source: source,
      cache: cache,
      clock: () => now.add(const Duration(minutes: 10)),
    );
    final later = (await fresh.load('1')).valueOrNull!;
    expect(later.isStale, isTrue);
    expect(later.departures, isEmpty, reason: 'Kurs ist inzwischen weg');
    expect(fresh.peek('1')!.departures, isEmpty);
  });

  group('Provider', () {
    Future<ProviderContainer> container({bool withKey = false}) async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sp),
          clockProvider.overrideWithValue(() => DateTime(2026, 7, 14, 8)),
          appConfigProvider.overrideWithValue(
            AppConfig(ojpApiKey: withKey ? 'test' : ''),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('ohne Key Demo, mit Key echte API', () async {
      final demo = await container();
      expect(demo.read(isDemoModeProvider), isTrue);
      expect(demo.read(transitGatewayProvider), isA<DemoTransitGateway>());
      final real = await container(withKey: true);
      expect(real.read(isDemoModeProvider), isFalse);
      expect(real.read(transitGatewayProvider), isA<OjpTransitGateway>());
    });

    test('Tafel lädt und aktualisiert', () async {
      final c = await container();
      final sub = c.listen(departureBoardProvider('8507000'), (_, _) {});
      addTearDown(sub.close);
      final board = await c.read(departureBoardProvider('8507000').future);
      expect(board.valueOrNull!.departures, isNotEmpty);
      await c.read(departureBoardProvider('8507000').notifier).refresh();
      expect(c.read(departureBoardProvider('8507000')).value!.isOk, isTrue);
    });

    test('Suche und Verlauf', () async {
      final c = await container();
      final sub = c.listen(stopSearchProvider('Chur'), (_, _) {});
      addTearDown(sub.close);
      final found = await c.read(stopSearchProvider('Chur').future);
      expect(found.valueOrNull!.single.name, 'Chur');

      final recent = c.read(recentStopsProvider.notifier);
      await recent.add(const Stop(id: '1', name: 'A'));
      await recent.add(const Stop(id: '2', name: 'B'));
      expect(c.read(recentStopsProvider).map((s) => s.id), ['2', '1']);
      await recent.clear();
      expect(c.read(recentStopsProvider), isEmpty);
    });
  });
}
