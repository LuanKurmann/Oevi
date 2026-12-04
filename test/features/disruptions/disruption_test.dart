import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/departures/domain/departure_repository.dart';
import 'package:oevi/features/disruptions/application/disruption_providers.dart';
import 'package:oevi/features/disruptions/domain/affected_disruption.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/demo_disruptions.dart';
import 'package:oevi/features/transit/data/ojp_transit_gateway.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:oevi/features/transit/domain/transit_gateway.dart';
import 'package:ojp_client/ojp_client.dart'
    show OjpClient, OjpTransport, Situation;
import 'package:shared_preferences/shared_preferences.dart';

String _fixture(String name) =>
    File('packages/ojp_client/test/fixtures/$name').readAsStringSync();

final _now = DateTime.utc(2026, 12, 3, 14);

Disruption _d(
  String id, {
  DateTime? start,
  DateTime? end,
  bool severe = false,
  List<String> lines = const [],
}) => Disruption(
  id: id,
  title: 'Meldung $id',
  severe: severe,
  lines: lines,
  validity: start == null ? const [] : [(start: start, end: end)],
);

void main() {
  group('Ursache', () {
    test('aus AlertCause', () {
      final cases = {
        'constructionWork': DisruptionCause.construction,
        'maintenanceWork': DisruptionCause.construction,
        'heavySnowFall': DisruptionCause.weather,
        'flooding': DisruptionCause.weather,
        'signalProblem': DisruptionCause.technical,
        'vehicleFailure': DisruptionCause.technical,
        'accident': DisruptionCause.accident,
        'personUnderTrain': DisruptionCause.accident,
        'specialEvent': DisruptionCause.event,
        'demonstration': DisruptionCause.event,
        'staffAbsence': DisruptionCause.other,
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        expect(DisruptionCause.classify(key, null), value, reason: key);
      }
    });

    test('unbestimmt → aus dem Grundtext in vier Sprachen', () {
      final cases = {
        'Der Grund dafür ist eine Veranstaltung.': DisruptionCause.event,
        'Motivo è una manifestazione.': DisruptionCause.event,
        'Des travaux en sont la cause.': DisruptionCause.construction,
        'The reason is engineering work.': DisruptionCause.construction,
        'Grund ist ein Unwetter.': DisruptionCause.weather,
        'La cause est une intempérie.': DisruptionCause.weather,
        'Grund ist eine Fahrleitungsstörung.': DisruptionCause.technical,
        'Il motivo è un guasto tecnico.': DisruptionCause.technical,
        'Grund ist ein Personenunfall.': DisruptionCause.accident,
        'Grund unbekannt.': DisruptionCause.other,
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        expect(
          DisruptionCause.classify('undefinedAlertCause', key),
          value,
          reason: key,
        );
      }
      expect(DisruptionCause.classify(null, null), DisruptionCause.other);
      expect(DisruptionCause.classify('unknown', ''), DisruptionCause.other);
      expect(DisruptionCause.fromName('weather'), DisruptionCause.weather);
      expect(DisruptionCause.fromName('x'), DisruptionCause.other);
    });
  });

  group('Disruption', () {
    final d = Disruption(
      id: 'a',
      title: 'Titel',
      cause: DisruptionCause.construction,
      planned: true,
      severe: true,
      validity: [
        (start: DateTime.utc(2026, 12, 5), end: DateTime.utc(2026, 12, 7)),
        (
          start: DateTime.utc(2026, 12, 3, 10),
          end: DateTime.utc(2026, 12, 3, 12),
        ),
      ],
      reason: 'R',
      description: 'D',
      consequence: 'C',
      recommendation: 'E',
      duration: 'Dauer',
      lines: const ['S1'],
      stops: const ['Bern'],
    );

    test('JSON hin und zurück', () {
      expect(Disruption.fromJson(d.toJson()), d);
      final minimal = Disruption(
        id: 'b',
        title: 'T',
        validity: [(start: DateTime.utc(2026), end: null)],
      );
      expect(Disruption.fromJson(minimal.toJson()), minimal);
      expect(minimal.toJson().keys, ['id', 'title', 'cause', 'validity']);
      expect(() => Disruption.fromJson(const {}), throwsFormatException);
      expect(
        Disruption.fromJson(const {
          'id': 'c',
          'title': 'T',
          'validity': [
            {'start': 'kaputt'},
            42,
          ],
          'lines': ['S1', 3],
        }),
        const Disruption(id: 'c', title: 'T', lines: ['S1']),
      );
    });

    test('Zeiten', () {
      expect(d.isActiveAt(_now), isFalse);
      expect(d.isActiveAt(DateTime.utc(2026, 12, 3, 11)), isTrue);
      expect(d.isOverAt(_now), isFalse);
      expect(d.isOverAt(DateTime.utc(2026, 12, 8)), isTrue);
      expect(d.nextStartAfter(_now), DateTime.utc(2026, 12, 5));
      expect(d.nextStartAfter(DateTime.utc(2026, 12, 6)), isNull);
      expect(d.endAfter(_now), DateTime.utc(2026, 12, 7));
      expect(d.endAfter(DateTime.utc(2026, 12, 8)), isNull);
      const open = Disruption(id: 'o', title: 'T');
      expect(open.isActiveAt(_now), isTrue);
      expect(open.isOverAt(_now), isFalse);
      expect(open.endAfter(_now), isNull);
      expect(_d('x', start: DateTime.utc(2026)).endAfter(_now), isNull);
    });

    test('Gleichheit, Text, Sortierung', () {
      expect(d, Disruption.fromJson(d.toJson()));
      expect(d.hashCode, Disruption.fromJson(d.toJson()).hashCode);
      expect(d, isNot(_d('a')));
      expect(d.toString(), 'Disruption(a, Titel)');
      final later = _d('later', start: DateTime.utc(2026, 12, 9));
      final soon = _d('soon', start: DateTime.utc(2026, 12, 4));
      final now = _d('now');
      final severeNow = _d('severe', severe: true);
      final list = [later, soon, now, severeNow]
        ..sort((a, b) => compareDisruptions(a, b, _now));
      expect(list.map((d) => d.id), ['severe', 'now', 'soon', 'later']);
    });
  });

  group('Tafel und Abfahrt', () {
    test('Meldungen im Offline-Speicher, vorbei → ausgeblendet', () {
      final board = DepartureBoard(
        stopId: 's',
        fetchedAt: _now,
        departures: [
          Departure(
            id: '1',
            line: '9',
            mode: TransitMode.tram,
            destination: 'Wabern',
            plannedTime: _now.add(const Duration(minutes: 5)),
            disruptionIds: const ['a'],
          ),
        ],
        disruptions: [
          _d('a'),
          _d('old', start: DateTime.utc(2026), end: DateTime.utc(2026, 2)),
        ],
      );
      final restored = DepartureBoard.fromJson(board.toJson());
      expect(restored, board);
      expect(restored.departures.single.disruptionIds, ['a']);
      expect(restored.departures.single.hasDisruption, isTrue);
      expect(board.upcoming(_now).disruptions.map((d) => d.id), ['a']);
      expect(board.asStale(Failure.offline).disruptions, hasLength(2));
      expect(board.disruption('a')?.id, 'a');
      expect(board.disruption('zz'), isNull);
      expect(
        Departure.fromJson({
          ...board.departures.single.toJson(),
          'disruptions': const ['a', 1],
        }).disruptionIds,
        ['a'],
      );
    });
  });

  group('OJP-Gateway mit echten Meldungen', () {
    Future<StopDepartures> load(String fixture, String language) async {
      final gateway = OjpTransitGateway(
        OjpClient(transport: _Reply(_fixture(fixture)), language: language),
        clock: () => _now,
      );
      return (await gateway.departures('x')).valueOrNull!;
    }

    test(
      'Biel: nur Meldungen mit Text, Abfahrten ohne leere Verweise',
      () async {
        final r = await load('real_ser_biel_situations_fr.xml', 'fr');
        expect(r.disruptions, hasLength(3));
        expect(r.disruptions.map((d) => d.cause).toSet(), {
          DisruptionCause.construction,
        });
        expect(r.disruptions.every((d) => d.planned), isTrue);
        expect(r.disruptions.first.title, startsWith('Le trafic ferroviaire'));
        final ids = {for (final d in r.disruptions) d.id};
        for (final dep in r.departures) {
          expect(ids.containsAll(dep.disruptionIds), isTrue);
        }
        // Die abgelaufene Meldung ohne Text hängt an allen Abfahrten, die
        // übrigen beginnen erst später: Heute trägt keine Abfahrt ein Badge.
        expect(r.departures.where((d) => d.hasDisruption), isEmpty);
      },
    );

    test('Lugano: Veranstaltung aus dem Grundtext erkannt', () async {
      final r = await load('real_ser_lugano_situations_it.xml', 'it');
      expect(r.disruptions, hasLength(2));
      expect(
        r.disruptions.map((d) => d.cause),
        everyElement(DisruptionCause.event),
      );
      final lines = r.disruptions.firstWhere((d) => d.lines.isNotEmpty);
      expect(lines.lines, ['19', '441', '461', '462']);
      expect(lines.consequence, contains('ritardi'));
      expect(
        r.departures.firstWhere((d) => d.line == '461').disruptionIds,
        hasLength(2),
      );
    });

    test('Schweregrad', () {
      Disruption map(String? severity) => disruptionFromOjp(
        Situation(id: 'x', summary: 'T', severity: severity),
      );
      expect(map('severe').severe, isTrue);
      expect(map('verySevere').severe, isTrue);
      expect(map('normal').severe, isFalse);
      expect(map(null).severe, isFalse);
      expect(disruptionFromOjp(const Situation(id: 'y')).title, isEmpty);
    });
  });

  group('Demo-Meldungen', () {
    final now = DateTime(2026, 12, 3, 10);

    test('in vier Sprachen, je Haltestelle', () {
      for (final lang in ['de', 'fr', 'it', 'en', 'rm']) {
        expect(demoDisruptions('demo:bern-zytglogge', now, lang), hasLength(1));
      }
      expect(
        demoDisruptions('demo:bern-zytglogge', now, 'fr').single.title,
        contains('cortège'),
      );
      expect(
        demoDisruptions('demo:bern-zytglogge', now, 'rm').single.title,
        contains('Umzugs'),
      );
      final storm = demoDisruptions(
        'demo:luzern-bahnhofquai',
        now,
        'it',
      ).single;
      expect(storm.severe, isTrue);
      expect(storm.isActiveAt(now.toUtc()), isTrue);
      final work = demoDisruptions('8503000', now, 'en').single;
      expect(work.cause, DisruptionCause.construction);
      expect(work.isActiveAt(now.toUtc()), isFalse);
      expect(
        work.nextStartAfter(now.toUtc())!.toLocal().weekday,
        DateTime.saturday,
      );
      expect(demoDisruptions('8507000', now, 'de'), isEmpty);
    });
  });

  group('Störungen der Favoriten', () {
    const bern = Stop(id: 'bern', name: 'Bern');
    const thun = Stop(id: 'thun', name: 'Thun');
    final dep = Departure(
      id: '1',
      line: 'S1',
      mode: TransitMode.sbahn,
      destination: 'Thun',
      plannedTime: _now.add(const Duration(minutes: 5)),
    );

    DepartureBoard board(String stop, List<Disruption> list) => DepartureBoard(
      stopId: stop,
      fetchedAt: _now,
      departures: [dep],
      disruptions: list,
    );

    test('zusammengeführt mit betroffenen Favoriten und Linienfarbe', () {
      final shared = _d('shared', lines: const ['S1', 'X']);
      final result = collectDisruptions([
        (const Favorite(stop: bern), board('bern', [shared])),
        (
          const Favorite(stop: thun, label: 'Thun'),
          board('thun', [shared, _d('soon', start: DateTime.utc(2026, 12, 9))]),
        ),
        (const Favorite(stop: thun), board('thun', [shared])),
      ], _now);
      expect(result.map((a) => a.disruption.id), ['shared', 'soon']);
      expect(result.first.favorites.map((f) => f.id), ['bern', 'thun']);
      expect(result.first.lineModes, {'S1': TransitMode.sbahn});
    });

    Future<ProviderContainer> container(
      Map<String, Result<StopDepartures>> replies,
      List<Favorite> favorites,
    ) async {
      SharedPreferences.setMockInitialValues({
        SharedPrefsFavoritesRepository.key:
            '[${favorites.map((f) => '{"stop":{"id":"${f.id}","name":"${f.stop.name}"}}').join(',')}]',
      });
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => _now),
          transitGatewayProvider.overrideWithValue(_Gateway(replies)),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test(
      'Provider: Erfolg, Teilausfall, Totalausfall, keine Favoriten',
      () async {
        final ok = (departures: <Departure>[dep], disruptions: [_d('a')]);
        var c = await container(
          {'bern': Result.ok(ok), 'thun': const Result.err(Failure.offline)},
          const [Favorite(stop: bern), Favorite(stop: thun)],
        );
        final partial = await c.read(favoriteDisruptionsProvider.future);
        expect(partial.valueOrNull!.items.single.disruption.id, 'a');
        // Eine Tafel fehlte → nicht vollständig.
        expect(partial.valueOrNull!.complete, isFalse);
        expect(c.read(activeDisruptionCountProvider), 1);

        c = await container(
          {'bern': const Result.err(Failure.rateLimited)},
          const [Favorite(stop: bern)],
        );
        expect(
          (await c.read(favoriteDisruptionsProvider.future)).failureOrNull,
          Failure.rateLimited,
        );
        expect(c.read(activeDisruptionCountProvider), 0);

        c = await container({}, const []);
        final empty = (await c.read(favoriteDisruptionsProvider.future))
            .valueOrNull!;
        expect(empty.items, isEmpty);
        expect(empty.complete, isTrue);
      },
    );
  });

  group('Sprache der Inhalte', () {
    Future<ProviderContainer> make({
      String? chosen,
      String system = 'it',
    }) async {
      SharedPreferences.setMockInitialValues({'settings.language': ?chosen});
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          systemLanguageProvider.overrideWithValue(system),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('gewählt, sonst System, sonst Deutsch', () async {
      expect((await make(chosen: 'fr')).read(contentLanguageProvider), 'fr');
      expect((await make()).read(contentLanguageProvider), 'it');
      expect((await make(system: 'ja')).read(contentLanguageProvider), 'de');
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(c.read(systemLanguageProvider), isNotEmpty);
    });
  });
}

class _Reply implements OjpTransport {
  new(this.body);
  final String body;

  @override
  Future<String> send(String requestXml) async => body;
}

class _Gateway implements TransitGateway {
  new(this.replies);
  final Map<String, Result<StopDepartures>> replies;

  @override
  Future<Result<StopDepartures>> departures(String stopId) async =>
      replies[stopId] ?? const Result.err(Failure.unknown);

  @override
  Future<Result<List<Stop>>> searchStops(String query) async =>
      const Result.ok([]);

  @override
  Future<Result<List<Stop>>> stopsNear(
    GeoPoint position, {
    int radiusMeters = 1000,
  }) async => const Result.ok([]);
}
