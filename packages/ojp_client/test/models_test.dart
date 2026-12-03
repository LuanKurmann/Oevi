import 'package:ojp_client/ojp_client.dart';
import 'package:test/test.dart';

void main() {
  group('GeoPosition', () {
    test('akzeptiert gültige Werte inkl. Grenzen', () {
      expect(GeoPosition(latitude: 46.948, longitude: 7.439).latitude, 46.948);
      expect(() => GeoPosition(latitude: 90, longitude: 180), returnsNormally);
      expect(
        () => GeoPosition(latitude: -90, longitude: -180),
        returnsNormally,
      );
    });

    test('lehnt ungültige Werte ab', () {
      expect(
        () => GeoPosition(latitude: 91, longitude: 0),
        throwsArgumentError,
      );
      expect(
        () => GeoPosition(latitude: 0, longitude: -181),
        throwsArgumentError,
      );
      expect(
        () => GeoPosition(latitude: double.nan, longitude: 0),
        throwsArgumentError,
      );
      expect(
        () => GeoPosition(latitude: 0, longitude: double.infinity),
        throwsArgumentError,
      );
    });

    test('tryCreate liefert null statt Fehler', () {
      expect(GeoPosition.tryCreate(latitude: 100, longitude: 0), isNull);
      expect(
        GeoPosition.tryCreate(latitude: 46.9, longitude: 7.4),
        GeoPosition(latitude: 46.9, longitude: 7.4),
      );
    });

    test('rundet für den Datenschutz (Standard ≈ 100 m)', () {
      final p = GeoPosition(latitude: 46.948834, longitude: 7.439136);
      expect(p.rounded(), GeoPosition(latitude: 46.949, longitude: 7.439));
      expect(p.rounded(1), GeoPosition(latitude: 46.9, longitude: 7.4));
      expect(p.rounded(0), GeoPosition(latitude: 47, longitude: 7));
    });

    test('rounded lehnt unsinnige Stellenzahl ab', () {
      final p = GeoPosition(latitude: 1, longitude: 1);
      expect(() => p.rounded(-1), throwsRangeError);
      expect(() => p.rounded(8), throwsRangeError);
    });

    test('Gleichheit und toString', () {
      final a = GeoPosition(latitude: 1, longitude: 2);
      final b = GeoPosition(latitude: 1, longitude: 2);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(GeoPosition(latitude: 1, longitude: 3)));
      expect(a.toString(), contains('1.0'));
    });
  });

  group('TransportMode.fromOjp', () {
    final cases = <(String?, String?, String?, TransportMode)>[
      ('rail', 'interRegionalRailService', 'IC', TransportMode.train),
      ('rail', null, 'IR', TransportMode.train),
      ('rail', 'suburbanRailway', null, TransportMode.sbahn),
      ('rail', null, 'S', TransportMode.sbahn),
      ('rail', null, 'SN', TransportMode.sbahn),
      ('rail', null, ' s ', TransportMode.sbahn),
      ('rail', 'rackAndPinionRailway', null, TransportMode.cogwheel),
      ('suburbanRail', null, null, TransportMode.sbahn),
      ('urbanRail', null, null, TransportMode.sbahn),
      ('tram', null, null, TransportMode.tram),
      ('TRAM', null, null, TransportMode.tram),
      ('bus', null, null, TransportMode.bus),
      ('coach', null, null, TransportMode.bus),
      ('trolleyBus', null, null, TransportMode.bus),
      ('water', null, null, TransportMode.ship),
      ('ferry', null, null, TransportMode.ship),
      ('telecabin', null, null, TransportMode.cablecar),
      ('cableway', null, null, TransportMode.cablecar),
      ('funicular', null, null, TransportMode.funicular),
      ('funicular', null, 'GB', TransportMode.cablecar),
      // Echte Daten: alle Bergbahnen als telecabin + FunicularSubmode.
      ('telecabin', 'funicular', null, TransportMode.cablecar),
      ('telecabin', 'funicular', 'FUN', TransportMode.funicular),
      ('telecabin', 'funicular', 'CC', TransportMode.cogwheel),
      ('telecabin', 'funicular', 'GB', TransportMode.cablecar),
      ('telecabin', 'funicular', 'LB', TransportMode.cablecar),
      ('telecabin', 'funicular', 'PB', TransportMode.cablecar),
      ('telecabin', 'funicular', 'SL', TransportMode.cablecar),
      ('telecabin', 'funicular', 'KB', TransportMode.cablecar),
      ('rail', 'local', 'CC', TransportMode.cogwheel),
      ('rail', 'local', 'R', TransportMode.train),
      ('metro', 'metro', 'M', TransportMode.metro),
      ('metro', null, null, TransportMode.metro),
      ('underground', null, null, TransportMode.metro),
      ('air', null, null, TransportMode.other),
      (null, null, null, TransportMode.other),
      ('', null, null, TransportMode.other),
    ];
    for (final (pt, sub, short, expected) in cases) {
      test('$pt/$sub/$short → ${expected.name}', () {
        expect(
          TransportMode.fromOjp(ptMode: pt, submode: sub, shortName: short),
          expected,
        );
      });
    }
  });

  group('Departure', () {
    final base = Departure(
      journeyRef: 'j1',
      operatingDayRef: '2026-12-03',
      lineName: 'IC 1',
      mode: TransportMode.train,
      destination: 'Zürich HB',
      timetabledTime: DateTime.utc(2026, 12, 3, 7, 12),
      plannedQuay: '7',
    );

    test('ohne Echtzeit: keine Verspätung, Fahrplanzeit gilt', () {
      expect(base.hasRealtime, isFalse);
      expect(base.delay, isNull);
      expect(base.effectiveTime, base.timetabledTime);
      expect(base.effectiveQuay, '7');
      expect(base.quayChanged, isFalse);
      expect(base.id, '2026-12-03|j1');
    });

    test('Verspätung, verfrühte Abfahrt und Gleisänderung', () {
      final late = Departure(
        journeyRef: 'j1',
        lineName: 'IC 1',
        mode: TransportMode.train,
        destination: 'Zürich HB',
        timetabledTime: DateTime.utc(2026, 12, 3, 7, 12),
        estimatedTime: DateTime.utc(2026, 12, 3, 7, 15),
        plannedQuay: '7',
        estimatedQuay: '8',
      );
      expect(late.delay, const Duration(minutes: 3));
      expect(late.effectiveTime, DateTime.utc(2026, 12, 3, 7, 15));
      expect(late.quayChanged, isTrue);
      expect(late.effectiveQuay, '8');
      expect(late.id, '|j1');

      final early = Departure(
        journeyRef: 'j2',
        lineName: 'S1',
        mode: TransportMode.sbahn,
        destination: 'Thun',
        timetabledTime: DateTime.utc(2026, 12, 3, 7, 12),
        estimatedTime: DateTime.utc(2026, 12, 3, 7, 11),
      );
      expect(early.delay, const Duration(minutes: -1));
      expect(early.quayChanged, isFalse);
    });

    test('gleiches Gleis gilt nicht als Änderung', () {
      final same = Departure(
        journeyRef: 'j',
        lineName: 'x',
        mode: TransportMode.bus,
        destination: 'y',
        timetabledTime: DateTime.utc(2026),
        plannedQuay: 'A',
        estimatedQuay: 'A',
      );
      expect(same.quayChanged, isFalse);
    });

    test('Wertgleichheit', () {
      Departure copy({List<String> refs = const [], bool cancelled = false}) =>
          Departure(
            journeyRef: 'j1',
            operatingDayRef: '2026-12-03',
            lineName: 'IC 1',
            mode: TransportMode.train,
            destination: 'Zürich HB',
            timetabledTime: DateTime.utc(2026, 12, 3, 7, 12),
            plannedQuay: '7',
            cancelled: cancelled,
            situationRefs: refs,
          );
      expect(copy(), base);
      expect(copy().hashCode, base.hashCode);
      expect(copy(cancelled: true), isNot(base));
      expect(copy(refs: ['a']), isNot(base));
      expect(copy(refs: ['a']), copy(refs: ['a']));
      expect(copy(refs: ['a']), isNot(copy(refs: ['b'])));
    });

    test('toString ist lesbar', () {
      expect(base.toString(), contains('IC 1 → Zürich HB'));
      final late = Departure(
        journeyRef: 'j',
        lineName: '9',
        mode: TransportMode.tram,
        destination: 'Wabern',
        timetabledTime: DateTime.utc(2026),
        estimatedTime: DateTime.utc(2026, 1, 1, 0, 2),
        cancelled: true,
      );
      expect(late.toString(), allOf(contains('+2′'), contains('ausgefallen')));
    });
  });

  group('StopPlace', () {
    test('Wertgleichheit inkl. Verkehrsmittel', () {
      const a = StopPlace(id: '1', name: 'Bern', modes: [TransportMode.train]);
      const b = StopPlace(id: '1', name: 'Bern', modes: [TransportMode.train]);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(const StopPlace(id: '1', name: 'Bern')));
      expect(
        a,
        isNot(
          const StopPlace(id: '1', name: 'Bern', modes: [TransportMode.bus]),
        ),
      );
      expect(a.toString(), 'StopPlace(1, Bern)');
    });
  });

  group('OjpException', () {
    test('Typen und Eigenschaften', () {
      const e = OjpHttpException('x', statusCode: 503);
      expect(e.isServerError, isTrue);
      expect(
        const OjpHttpException('x', statusCode: 404).isServerError,
        isFalse,
      );
      expect(e.toString(), 'OjpException(x)');
      const r = OjpRateLimitException('y', retryAfter: Duration(seconds: 5));
      expect(r.retryAfter, const Duration(seconds: 5));
      expect(const OjpNetworkException('n').message, 'n');
      expect(const OjpAuthException('a'), isA<OjpException>());
      expect(const OjpParseException('p'), isA<OjpException>());
      expect(const OjpServiceException('s'), isA<OjpException>());
    });
  });
}
