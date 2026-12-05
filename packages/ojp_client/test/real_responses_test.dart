import 'package:ojp_client/ojp_client.dart';
import 'package:test/test.dart';

import 'helpers/fixtures.dart';

/// Echte Antworten von opentransportdata.swiss (OJP 2.0, 3. Dezember 2026),
/// gekürzt und anonymisiert (siehe `test/fixtures/README.md`).
void main() {
  List<Departure> departures(String name) =>
      parseStopEventResponse(fixture(name));

  Departure byLine(List<Departure> list, String line, [String? to]) =>
      list.firstWhere(
        (d) => d.lineName == line && (to == null || d.destination == to),
      );

  group('Haltestellensuche', () {
    test('Zürich HB: SLOIDs, Namen, Position und Verkehrsmittel', () {
      final stops = parseLocationResponse(fixture('real_lir_zuerich_hb.xml'));
      expect(stops, hasLength(4));
      final hb = stops.first;
      expect(hb.id, 'ch:1:sloid:3000');
      expect(hb.name, 'Zürich HB');
      expect(hb.position, GeoPosition(latitude: 47.37818, longitude: 8.54021));
      expect(hb.modes, [TransportMode.train]);
      expect(hb.probability, 0.8);
      expect(stops[1].name, 'Zürich, Sihlpost/HB');
      expect(stops[1].modes, [TransportMode.tram, TransportMode.bus]);
    });

    test('Bergbahn ohne Kurzbezeichnung gilt vorsichtig als Seilbahn', () {
      final stops = parseLocationResponse(fixture('real_lir_guetsch.xml'));
      final chateau = stops.firstWhere(
        (s) => s.name == 'Luzern, Château Gütsch',
      );
      // Die API meldet telecabin + FunicularSubmode für alle Bergbahnen.
      expect(chateau.modes, [TransportMode.cablecar]);
      expect(stops.firstWhere((s) => s.name == 'Lenk, Gütsch').modes, [
        TransportMode.bus,
      ]);
    });

    test('Umkreissuche Bellevue: Tram, Schiff und Bahn', () {
      final stops = parseLocationResponse(fixture('real_lir_geo_bellevue.xml'));
      expect(stops, hasLength(6));
      expect(stops.map((s) => s.name), contains('Zürich Bellevue (See)'));
      final see = stops.firstWhere((s) => s.name == 'Zürich Bellevue (See)');
      expect(see.modes, [TransportMode.ship]);
      expect(stops.every((s) => s.position != null), isTrue);
    });

    test('Umkreissuche ohne Treffer (Antwort ohne ErrorCondition)', () {
      expect(parseLocationResponse(fixture('real_lir_geo_empty.xml')), isEmpty);
    });
  });

  group('Abfahrten', () {
    test('Zürich HB: Linien, Zeiten in UTC, Echtzeit und Gleise', () {
      final list = departures('real_ser_zuerich_hb.xml');
      expect(list.map((d) => d.lineName), ['IR35', 'S5', 'S3', 'IC3', 'IC5']);

      final ir = byLine(list, 'IR35');
      expect(ir.mode, TransportMode.train);
      expect(ir.destination, 'Bern');
      expect(ir.timetabledTime, DateTime.utc(2026, 12, 3, 10, 53));
      expect(ir.timetabledTime.isUtc, isTrue);
      expect(ir.delay, const Duration(minutes: 1));
      expect(ir.plannedQuay, '17');
      expect(ir.operatingDayRef, '2026-12-03');

      final s5 = byLine(list, 'S5');
      expect(s5.mode, TransportMode.sbahn);
      expect(s5.destination, 'Pfäffikon SZ');
      // „43/44“ → „43“ präzisiert nur, ist keine Gleisänderung.
      expect(s5.plannedQuay, '43/44');
      expect(s5.estimatedQuay, '43');
      expect(s5.quayChanged, isFalse);

      expect(byLine(list, 'IC3').mode, TransportMode.train);
    });

    test('Genève: Ausfall, Extrazug, Sektoren und Züge ohne Nummer', () {
      final list = departures('real_ser_geneve.xml');
      final ter = byLine(list, 'TER');
      expect(ter.destination, 'Grenoble');
      expect(ter.mode, TransportMode.train);
      expect(byLine(list, 'EC').mode, TransportMode.train);

      final rl2 = list.where((d) => d.lineName == 'RL2').toList();
      expect(rl2, hasLength(2));
      final cancelled = rl2.firstWhere((d) => d.cancelled);
      expect(cancelled.plannedQuay, '1');
      expect(cancelled.estimatedTime, isNull);
      final extra = rl2.firstWhere((d) => !d.cancelled);
      expect(extra.plannedQuay, '2');
      expect(extra.estimatedQuay, '1A-D');
      expect(extra.quayChanged, isTrue);
      expect(extra.delay, const Duration(seconds: 12));
    });

    test('Schiff: Produktkategorie statt interner Nummer, ohne Echtzeit', () {
      final list = departures('real_ser_luzern_bahnhofquai.xml');
      expect(list, isNotEmpty);
      for (final d in list) {
        expect(d.mode, TransportMode.ship);
        expect(d.lineName, 'BAT');
        expect(d.hasRealtime, isFalse);
      }
      expect(list.first.destination, 'Vitznau');
    });

    test('Vitznau: Zahnradbahn (CC) und Schiff', () {
      final list = departures('real_ser_vitznau.xml');
      final rigi = list.firstWhere((d) => d.destination == 'Rigi Kulm');
      expect(rigi.mode, TransportMode.cogwheel);
      expect(rigi.lineName, 'CC');
      expect(
        list.where((d) => d.mode == TransportMode.ship).map((d) => d.lineName),
        everyElement('BAT'),
      );
    });

    test('Gütschbahn ist eine Standseilbahn', () {
      final list = departures('real_ser_guetsch.xml');
      expect(list.map((d) => d.mode), everyElement(TransportMode.funicular));
      expect(list.first.lineName, 'FUN');
      expect(list.first.destination, 'Luzern, Château Gütsch');
    });

    test('Grindelwald Terminal: Gondelbahn und Regionalzug', () {
      final list = departures('real_ser_grindelwald_terminal.xml');
      final gondola = list.firstWhere((d) => d.destination == 'Eigergletscher');
      expect(gondola.mode, TransportMode.cablecar);
      expect(gondola.lineName, 'GB');
      final train = byLine(list, 'R61');
      expect(train.mode, TransportMode.train);
      expect(train.plannedQuay, '1');
    });

    test('Lausanne-Flon: Metro m1 und m2 ohne Gleis', () {
      final list = departures('real_ser_lausanne_flon.xml');
      expect(list.map((d) => d.mode), everyElement(TransportMode.metro));
      expect(list.map((d) => d.lineName).toSet(), {'m1', 'm2'});
      expect(list.every((d) => d.plannedQuay == null), isTrue);
      expect(
        list.map((d) => d.destination),
        contains('Lausanne, Ouchy-Olympique'),
      );
    });

    test('Lugano: Störungsbezug und italienische Ziele', () {
      final list = departures('real_ser_lugano_centro.xml');
      final bus = byLine(list, '461');
      expect(bus.mode, TransportMode.bus);
      expect(bus.destination, 'Tesserete, Stazione');
      expect(bus.situationRefs, [
        'ch:1:sstid:100754:6b0d4efb420db40e96899239:-1',
      ]);
      expect(bus.delay, Duration.zero);
      expect(
        list
            .where((d) => d.lineName != '461')
            .every((d) => d.situationRefs.isEmpty),
        isTrue,
      );
    });

    test('Bern, Zytglogge: Tram und Bus mit Kanten', () {
      final list = departures('real_ser_bern_zytglogge.xml');
      expect(list, hasLength(4));
      expect(list.map((d) => d.mode).toSet(), {
        TransportMode.tram,
        TransportMode.bus,
      });
      expect(list.every((d) => d.plannedQuay != null), isTrue);
      expect(list.map((d) => d.destination), contains('Fischermätteli'));
    });

    test('Richtung (DirectionRef H/R) je Fahrt', () {
      final bern = departures('real_ser_bern_zytglogge.xml');
      expect(bern.map((d) => d.direction).toSet(), {'H', 'R'});
      expect(bern.every((d) => d.direction != null), isTrue);
      // Gleiche Linie und Richtung → gleiche Ziele (eine Fahrtrichtung).
      final byKey = <String, Set<String>>{};
      for (final d in [...bern, ...departures('real_ser_lausanne_flon.xml')]) {
        (byKey['${d.lineName}|${d.direction}'] ??= {}).add(d.destination);
      }
      for (final MapEntry(:key, :value) in byKey.entries) {
        expect(value, hasLength(1), reason: key);
      }
    });

    test('unbekannte Haltestelle → leere Tafel statt Fehler', () {
      expect(departures('real_ser_unknown_stop.xml'), isEmpty);
    });

    test('Liste ist nach Fahrplanzeit sortiert', () {
      for (final name in [
        'real_ser_zuerich_hb.xml',
        'real_ser_geneve.xml',
        'real_ser_bern_zytglogge.xml',
      ]) {
        final times = departures(name).map((d) => d.timetabledTime).toList();
        final sorted = [...times]..sort();
        expect(times, sorted, reason: name);
      }
    });
  });

  group('isQuayChange', () {
    test('Präzisierungen sind keine Änderung', () {
      expect(isQuayChange('41/42', '42'), isFalse);
      expect(isQuayChange('7', '7AB'), isFalse);
      expect(isQuayChange('7', '7'), isFalse);
      expect(isQuayChange('B', 'b'), isFalse);
    });

    test('echte Wechsel', () {
      expect(isQuayChange('2', '1A-D'), isTrue);
      expect(isQuayChange('43/44', '44/45'), isTrue);
      expect(isQuayChange('A', 'B'), isTrue);
      expect(isQuayChange('5', '4'), isTrue);
    });

    test('leere Angaben werden wörtlich verglichen', () {
      expect(isQuayChange('/', '/'), isFalse);
      expect(isQuayChange('/', '3'), isTrue);
    });
  });

  group('displayLineName', () {
    test('interne Nummern nur bei Schiffen und Bergbahnen ersetzen', () {
      expect(
        displayLineName(
          published: '3600',
          shortName: 'BAT',
          mode: TransportMode.ship,
        ),
        'BAT',
      );
      expect(
        displayLineName(
          published: '31',
          shortName: 'B',
          mode: TransportMode.bus,
        ),
        '31',
      );
      expect(
        displayLineName(
          published: '2510',
          shortName: null,
          mode: TransportMode.funicular,
        ),
        '2510',
      );
      expect(
        displayLineName(
          published: null,
          shortName: 'IC',
          mode: TransportMode.train,
        ),
        'IC',
      );
      expect(
        displayLineName(
          published: null,
          shortName: null,
          mode: TransportMode.other,
        ),
        '',
      );
    });
  });
}
