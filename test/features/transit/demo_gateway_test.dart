import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';

void main() {
  final morning = DateTime(2026, 7, 14, 8, 3);
  final gateway = DemoTransitGateway(
    clock: () => morning,
    latency: Duration.zero,
  );

  group('Suche', () {
    test('findet nach Anfang, Akzenten und Tippfehler', () async {
      Future<List<String>> names(String q) async =>
          (await gateway.searchStops(q)).valueOrNull!
              .map((s) => s.name)
              .toList();
      expect((await names('zür')).first, 'Zürich HB');
      expect(await names('zurich bell'), ['Zürich, Bellevue']);
      expect(await names('Bern'), ['Bern', 'Bern, Zytglogge']);
      expect(await names('Lusern'), contains('Luzern'));
      expect(await names('Xanadu'), isEmpty);
      expect(await names(''), isEmpty);
    });

    test('mit künstlicher Wartezeit', () async {
      final slow = DemoTransitGateway(
        clock: () => morning,
        latency: const Duration(milliseconds: 1),
      );
      expect(
        (await slow.searchStops('Chur')).valueOrNull!.single.id,
        '8509000',
      );
    });
  });

  group('Abfahrten', () {
    test('sortiert, nur kommende, höchstens 30, deterministisch', () async {
      final list = (await gateway.departures('8503000'))
          .valueOrNull!
          .departures;
      expect(list, hasLength(30));
      for (var i = 1; i < list.length; i++) {
        expect(
          list[i].effectiveTime.isBefore(list[i - 1].effectiveTime),
          isFalse,
        );
      }
      expect(list.any((d) => d.hasLeft(morning)), isFalse);
      final again = (await gateway.departures('8503000'))
          .valueOrNull!
          .departures;
      expect(again, list);
    });

    test('enthält Verspätungen, Ausfälle und Gleisänderungen', () {
      final all = [
        for (final s in DemoTransitGateway.stops)
          for (var h = 6; h < 23; h += 2)
            ...DemoTransitGateway.departuresAt(
              DemoStop.byId(s.id),
              DateTime(2026, 7, 14, h),
            ),
      ];
      expect(all.where((d) => d.delayMinutes >= 5), isNotEmpty);
      expect(all.where((d) => d.cancelled), isNotEmpty);
      expect(all.where((d) => d.quayChanged), isNotEmpty);
      expect(all.where((d) => d.hasDisruption), isNotEmpty);
      expect(
        {for (final d in all) d.mode},
        containsAll([
          TransitMode.train,
          TransitMode.sbahn,
          TransitMode.tram,
          TransitMode.bus,
          TransitMode.ship,
          TransitMode.cablecar,
          TransitMode.funicular,
          TransitMode.cogwheel,
          TransitMode.metro,
        ]),
      );
    });

    test('nachts fährt nichts, unbekannte Haltestelle ist leer', () async {
      final night = DemoTransitGateway(
        clock: () => DateTime(2026, 7, 14, 2, 30),
        latency: Duration.zero,
      );
      expect(
        (await night.departures('8503000')).valueOrNull!.departures,
        isEmpty,
      );
      expect(
        (await gateway.departures('gibts-nicht')).valueOrNull!.departures,
        isEmpty,
      );
    });
  });

  group('In der Nähe', () {
    Future<List<String>> near(GeoPoint p, {int radius = 1000}) async =>
        (await gateway.stopsNear(
          p,
          radiusMeters: radius,
        )).valueOrNull!.map((s) => s.name).toList();

    test('Treffer im Umkreis, nach Entfernung sortiert', () async {
      expect(await near(const GeoPoint(47.3772, 8.5402)), ['Zürich HB']);
      expect(await near(const GeoPoint(47.3672, 8.5449), radius: 2000), [
        'Zürich, Bellevue',
        'Zürich HB',
      ]);
    });

    test('weit weg von allem: die sechs nächsten Demo-Haltestellen', () async {
      // Bei Interlaken: keine Demo-Haltestelle im Umkreis.
      final hits = await near(const GeoPoint(46.686, 7.863));
      expect(hits, hasLength(6));
      expect(hits.first, 'Bern, Zytglogge');
    });
  });
}
