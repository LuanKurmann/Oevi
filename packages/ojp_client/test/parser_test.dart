import 'package:ojp_client/ojp_client.dart';
import 'package:test/test.dart';

import 'helpers/fixtures.dart';

void main() {
  group('parseLocationResponse', () {
    final stops = parseLocationResponse(fixture('lir_bern.xml'));

    test('liefert nur Haltestellen, ohne Duplikate und Unvollständige', () {
      expect(stops.map((s) => s.id), [
        '8507000',
        '8576646',
        '8589999',
        '8501111',
      ]);
    });

    test('liest Name, Position, Verkehrsmittel und Wahrscheinlichkeit', () {
      final bern = stops.first;
      expect(bern.name, 'Bern');
      expect(
        bern.position,
        GeoPosition(latitude: 46.94883, longitude: 7.43913),
      );
      expect(bern.modes, [TransportMode.train, TransportMode.sbahn]);
      expect(bern.probability, 1.0);

      final bahnhof = stops[1];
      expect(bahnhof.modes, [TransportMode.tram, TransportMode.bus]);
      expect(bahnhof.probability, closeTo(0.92, 1e-9));
    });

    test(
      'nutzt Place/Name als Rückfall und verwirft ungültige Koordinaten',
      () {
        final fallback = stops[2];
        expect(fallback.name, 'Bern, Fallback-Name');
        expect(fallback.position, isNull);
        expect(fallback.modes, isEmpty);
        expect(fallback.probability, isNull);
      },
    );

    test('unvollständige Position ergibt null', () {
      expect(stops[3].position, isNull);
    });

    test('„keine Treffer“ ergibt leere Liste', () {
      expect(parseLocationResponse(fixture('lir_no_results.xml')), isEmpty);
    });

    test('falsche Delivery wirft OjpParseException', () {
      expect(
        () => parseLocationResponse(fixture('wrong_delivery.xml')),
        throwsA(isA<OjpParseException>()),
      );
    });
  });

  group('parseStopEventResponse', () {
    final deps = parseStopEventResponse(fixture('ser_bern.xml'));

    test(
      'sortiert nach Fahrplanzeit, entfernt Duplikate und Unvollständige',
      () {
        expect(deps.map((d) => d.lineName), ['IC 1', '9', 'S1', '10', '19']);
      },
    );

    test('pünktlicher Zug mit Gleis, deutscher Text bevorzugt', () {
      final ic = deps[0];
      expect(ic.journeyRef, 'ch:1:sjyid:100001:720-001');
      expect(ic.operatingDayRef, '2026-12-03');
      expect(ic.lineRef, 'ojp:91001:IC1');
      expect(ic.mode, TransportMode.train);
      expect(ic.destination, 'Zürich HB');
      expect(ic.timetabledTime, DateTime.utc(2026, 12, 3, 6, 12));
      expect(ic.delay, Duration.zero);
      expect(ic.plannedQuay, '7');
      expect(ic.quayChanged, isFalse);
      expect(ic.cancelled, isFalse);
      expect(ic.situationRefs, isEmpty);
    });

    test('Französisch wird bevorzugt, wenn gewünscht', () {
      final fr = parseStopEventResponse(
        fixture('ser_bern.xml'),
        language: 'fr',
      );
      expect(fr.first.lineName, 'IC 1 (fr)');
      expect(fr.first.destination, 'Zurich HB');
      // Kein französischer Text vorhanden → erster verfügbarer Text
      expect(fr[1].destination, 'Wabern, Gurtenbahn');
    });

    test('Tram ohne Echtzeit', () {
      final tram = deps[1];
      expect(tram.mode, TransportMode.tram);
      expect(tram.hasRealtime, isFalse);
      expect(tram.plannedQuay, 'B');
    });

    test('verspätete S-Bahn mit Gleisänderung', () {
      final s1 = deps[2];
      expect(s1.mode, TransportMode.sbahn);
      expect(s1.delay, const Duration(minutes: 4));
      expect(s1.plannedQuay, '5');
      expect(s1.estimatedQuay, '7');
      expect(s1.quayChanged, isTrue);
    });

    test('Ausfall mit Störungsbezügen', () {
      final bus = deps[3];
      expect(bus.cancelled, isTrue);
      expect(bus.situationRefs, [
        'ch:1:sstid:100001:8d1c-0001',
        'ch:1:sstid:100001:8d1c-0002',
      ]);
    });

    test('NotServicedStop gilt als Ausfall', () {
      expect(deps[4].cancelled, isTrue);
      expect(deps[4].destination, 'Blinzern');
    });

    test('andere Präfixe, Mitternacht, Zeitzonen, Schiff und Gondel', () {
      final list = parseStopEventResponse(
        fixture('ser_midnight_and_modes.xml'),
        language: 'it',
      );
      expect(list.map((d) => d.journeyRef), ['ship-1', 'cable-1']);
      final ship = list[0];
      expect(ship.mode, TransportMode.ship);
      expect(ship.delay, const Duration(minutes: 5));
      expect(ship.effectiveTime.day, 4);
      expect(ship.plannedQuay, 'Molo 2');
      final cable = list[1];
      expect(cable.mode, TransportMode.cablecar);
      expect(cable.timetabledTime, DateTime.utc(2026, 12, 4, 0, 5));
      expect(cable.timetabledTime.isUtc, isTrue);
    });

    test('ältere Feldnamen (OJP 1.0) und Rückfall auf Kurzname', () {
      final list = parseStopEventResponse(fixture('ser_ojp1_style.xml'));
      expect(list[0].lineName, 'S3');
      expect(list[0].mode, TransportMode.sbahn);
      expect(list[0].plannedQuay, '3');
      expect(list[0].estimatedQuay, '4');
      expect(list[0].delay, const Duration(minutes: -1));
      expect(list[1].lineName, 'R');
      expect(list[1].destination, '');
      expect(list[1].operatingDayRef, isNull);
    });

    test('„keine Abfahrten“ ergibt leere Liste', () {
      expect(parseStopEventResponse(fixture('ser_no_events.xml')), isEmpty);
    });

    test('Dienstfehler wirft OjpServiceException mit Text', () {
      expect(
        () => parseStopEventResponse(fixture('ser_error.xml')),
        throwsA(
          isA<OjpServiceException>().having(
            (e) => e.message,
            'message',
            allOf(contains('LOCATIONUNSERVED'), contains('not served')),
          ),
        ),
      );
    });

    test('Fehler ohne Text', () {
      expect(
        () => parseStopEventResponse(fixture('ser_error_empty.xml')),
        throwsA(
          isA<OjpServiceException>().having(
            (e) => e.message,
            'message',
            'Unbekannter OJP-Fehler',
          ),
        ),
      );
    });

    test('falsche Delivery wirft OjpParseException', () {
      expect(
        () => parseStopEventResponse(fixture('wrong_delivery.xml')),
        throwsA(isA<OjpParseException>()),
      );
    });
  });

  group('ungültige Antworten', () {
    for (final name in ['malformed.xml', 'not_ojp.xml']) {
      test('$name wirft OjpParseException', () {
        expect(
          () => parseStopEventResponse(fixture(name)),
          throwsA(isA<OjpParseException>()),
        );
        expect(
          () => parseLocationResponse(fixture(name)),
          throwsA(isA<OjpParseException>()),
        );
      });
    }

    test('leerer Body wirft OjpParseException', () {
      expect(
        () => parseStopEventResponse(''),
        throwsA(isA<OjpParseException>()),
      );
    });
  });
}
