import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oevi/core/config/app_config.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/disruptions/application/disruption_providers.dart';
import 'package:oevi/features/disruptions/data/server_disruption_feed.dart';
import 'package:oevi/features/disruptions/domain/affected_disruption.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/disruptions/domain/disruption_feed.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:shared_preferences/shared_preferences.dart';

String get _real =>
    File('test/fixtures/real_server_disruptions_de.json').readAsStringSync();

/// Zeitpunkt der Aufzeichnung (5.12.2026, ca. 20 Uhr).
final _now = DateTime.utc(2026, 12, 5, 19, 10);

void main() {
  test('echte Antwort des Servers', () {
    final r = parseServerDisruptions(_real).valueOrNull!;
    expect(r.available, isTrue);
    expect(r.updatedAt, isNotNull);
    expect(r.items, hasLength(16));
    final lift = r.items.firstWhere(
      (n) => n.disruption.title.contains('Riponne'),
    );
    expect(lift.disruption.lines, ['m2']);
    expect(lift.disruption.stops, ['Lausanne, Riponne-M. Béjart']);
    expect(lift.stopRefs, {'ch:1:sloid:90442'});
    expect(lift.disruption.duration, 'Dauer: bis auf Weiteres');
    expect(lift.disruption.isActiveAt(_now), isTrue);
    // 2500-12-31 heisst „bis auf Weiteres“.
    expect(lift.disruption.validity.single.end, isNull);
    expect(affectsStop(lift, 'ch:1:sloid:90442'), isTrue);
    expect(affectsStop(lift, 'ch:1:sloid:9044'), isFalse);
    final basel = r.items.firstWhere(
      (n) => n.stopRefs.contains('ch:1:sloid:10'),
    );
    // Auch Kanten zählen zur Haltestelle.
    expect(basel.stopRefs, contains('ch:1:sloid:10:6:11'));
  });

  test('unvollständig, kaputt, Schweregrad, nur Beschreibung', () {
    expect(parseServerDisruptions('{').failureOrNull, Failure.invalidData);
    expect(parseServerDisruptions('[]').failureOrNull, Failure.invalidData);
    final r = parseServerDisruptions('''
{"available": false, "situations": [
  {"id": "a", "description": "Nur Text", "severity": "verySevere",
   "validity": [{"start": "kaputt"}, {"start": "2026-12-05T10:00:00Z"}]},
  {"id": "b"},
  {"summary": "ohne id"},
  "Unsinn"
]}''').valueOrNull!;
    expect(r.available, isFalse);
    final d = r.items.single.disruption;
    expect(d.title, 'Nur Text');
    expect(d.description, isNull);
    expect(d.severe, isTrue);
    expect(d.validity.single.end, isNull);
  });

  group('Abfrage', () {
    Future<Result<NetworkDisruptions>> fetch(
      http.Response Function(http.Request) answer, {
      Set<String> stops = const {},
      List<Uri>? seen,
    }) => ServerDisruptionFeed(
      MockClient((r) async {
        seen?.add(r.url);
        return answer(r);
      }),
      Uri.parse('https://oevi.test/disruptions'),
    ).fetch(language: 'fr', stops: stops);

    test('sendet Haltestellen und Sprache', () async {
      final seen = <Uri>[];
      final r = await fetch(
        (_) => http.Response('kein JSON', 200),
        stops: {'ch:1:sloid:90014', 'ch:1:sloid:7000'},
        seen: seen,
      );
      expect(seen.single.queryParametersAll['stop'], hasLength(2));
      expect(seen.single.queryParameters['lang'], 'fr');
      expect(r.failureOrNull, Failure.invalidData);
    });

    test('Statuscodes und Netzfehler', () async {
      expect(
        (await fetch((_) => http.Response('', 429))).failureOrNull,
        Failure.rateLimited,
      );
      expect(
        (await fetch((_) => http.Response('', 503))).failureOrNull,
        Failure.serviceUnavailable,
      );
      expect(
        (await fetch((_) => http.Response('', 404))).failureOrNull,
        Failure.invalidData,
      );
      expect(
        (await fetch((_) => throw http.ClientException('weg'))).failureOrNull,
        Failure.offline,
      );
      final slow = await ServerDisruptionFeed(
        MockClient(
          (_) => Future.delayed(
            const Duration(milliseconds: 50),
            () => http.Response('{}', 200),
          ),
        ),
        Uri.parse('https://oevi.test/disruptions'),
        timeout: const Duration(milliseconds: 1),
      ).fetch(language: 'de');
      expect(slow.failureOrNull, Failure.offline);
    });
  });

  test('Zuordnung zu Favoriten und Zusammenführen', () {
    const fisch = Favorite(
      stop: Stop(id: 'ch:1:sloid:90014', name: 'Bern, Fischermätteli'),
    );
    const other = Favorite(
      stop: Stop(id: 'ch:1:sloid:1', name: 'X'),
    );
    final net = (
      disruption: Disruption(
        id: 'sx',
        title: 'Bauarbeiten',
        validity: [(start: DateTime.utc(2026, 12), end: null)],
      ),
      stopRefs: {'ch:1:sloid:90014:0:4'},
    );
    final over = (
      disruption: Disruption(
        id: 'old',
        title: 'Vorbei',
        validity: [
          (start: DateTime.utc(2026, 11), end: DateTime.utc(2026, 11, 2)),
        ],
      ),
      stopRefs: {'ch:1:sloid:90014'},
    );
    final matched = matchFavorites([fisch, other], [net, over]);
    expect(matched.map((m) => (m.$1.id, m.$2.id)), [
      (fisch.id, 'sx'),
      (fisch.id, 'old'),
    ]);
    final items = collectDisruptions(
      [
        (
          fisch,
          DepartureBoard(
            stopId: fisch.stop.id,
            departures: const [],
            fetchedAt: _now,
          ),
        ),
      ],
      _now,
      network: [...matched, (fisch, net.disruption)],
    );
    expect(items.single.disruption.id, 'sx');
    expect(items.single.favorites, [fisch]);
  });

  group('Provider', () {
    Future<ProviderContainer> make({
      required Result<NetworkDisruptions> Function() answer,
      bool server = true,
    }) async {
      SharedPreferences.setMockInitialValues({
        SharedPrefsFavoritesRepository.key:
            '[{"stop":{"id":"ch:1:sloid:90442","name":"Riponne"}}]',
      });
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => _now),
          isDemoModeProvider.overrideWithValue(false),
          appConfigProvider.overrideWithValue(
            AppConfig.fromValues(
              ojpApiKey: '',
              ojpEndpoint: '',
              server: server ? 'https://oevi.test' : '',
            ),
          ),
          if (server) disruptionFeedProvider.overrideWithValue(_Feed(answer)),
          transitGatewayProvider.overrideWithValue(
            DemoTransitGateway(clock: () => _now, latency: Duration.zero),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('ohne Server kein Dienst', () async {
      final c = await make(
        answer: () => const Result.err(Failure.unknown),
        server: false,
      );
      expect(c.read(disruptionFeedProvider), isNull);
      expect(await c.read(swissDisruptionsProvider.future), isNull);
    });

    test('mit Server: echter Client, Liste für die ganze Schweiz', () async {
      final c = await make(answer: () => parseServerDisruptions(_real));
      final swiss = (await c.read(swissDisruptionsProvider.future))!;
      expect(swiss.valueOrNull!.items, hasLength(16));
      // Der Lift in Riponne betrifft den Favoriten.
      final fav = (await c.read(favoriteDisruptionsProvider.future))
          .valueOrNull!;
      expect(fav.items.single.disruption.lines, ['m2']);
      expect(fav.complete, isTrue);
    });

    test('Dienst gestört: Favoriten trotzdem, aber unvollständig', () async {
      final c = await make(
        answer: () => const Result.err(Failure.serviceUnavailable),
      );
      final fav = (await c.read(favoriteDisruptionsProvider.future))
          .valueOrNull!;
      expect(fav.items, isEmpty);
      expect(fav.complete, isFalse);
    });

    test('echter Dienst wird ohne Überschreibung gebaut', () {
      final c = ProviderContainer(
        overrides: [
          isDemoModeProvider.overrideWithValue(false),
          appConfigProvider.overrideWithValue(
            AppConfig.fromValues(
              ojpApiKey: '',
              ojpEndpoint: '',
              server: 'https://oevi.test',
            ),
          ),
        ],
      );
      addTearDown(c.dispose);
      expect(c.read(disruptionFeedProvider), isA<ServerDisruptionFeed>());
    });
  });
}

class _Feed implements DisruptionFeed {
  new(this.answer);
  final Result<NetworkDisruptions> Function() answer;

  @override
  Future<Result<NetworkDisruptions>> fetch({
    required String language,
    Set<String> stops = const {},
  }) async => answer();
}
