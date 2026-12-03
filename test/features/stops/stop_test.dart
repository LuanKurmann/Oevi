import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/features/stops/domain/name_matching.dart';
import 'package:oevi/features/stops/domain/recent_stops.dart';
import 'package:oevi/features/stops/domain/stop.dart';

const _bern = Stop(
  id: '8507000',
  name: 'Bern',
  latitude: 46.9,
  longitude: 7.4,
  modes: [TransitMode.train, TransitMode.tram],
);

void main() {
  group('Stop', () {
    test('JSON hin und zurück', () {
      expect(Stop.fromJson(_bern.toJson()), _bern);
      const bare = Stop(id: 'x', name: 'X');
      expect(bare.toJson(), {'id': 'x', 'name': 'X'});
      expect(Stop.fromJson(bare.toJson()), bare);
      expect(bare.hasPosition, isFalse);
      expect(_bern.hasPosition, isTrue);
    });

    test('unbrauchbares JSON wirft FormatException', () {
      expect(() => Stop.fromJson(const {'name': 'X'}), throwsFormatException);
      expect(
        () => Stop.fromJson(const {'id': '', 'name': 'X'}),
        throwsFormatException,
      );
      expect(() => Stop.fromJson(const {'id': 'x'}), throwsFormatException);
    });

    test('Gleichheit und Text', () {
      expect(_bern, Stop.fromJson(_bern.toJson()));
      expect(_bern.hashCode, Stop.fromJson(_bern.toJson()).hashCode);
      expect(_bern, isNot(const Stop(id: '8507000', name: 'Bern')));
      expect(
        _bern,
        isNot(
          const Stop(
            id: '8507000',
            name: 'Bern',
            latitude: 46.9,
            longitude: 7.4,
            modes: [TransitMode.tram, TransitMode.train],
          ),
        ),
      );
      expect(_bern.toString(), 'Stop(8507000, Bern)');
    });

    test('unbekanntes Verkehrsmittel → other', () {
      expect(TransitMode.fromName('tram'), TransitMode.tram);
      expect(TransitMode.fromName('hovercraft'), TransitMode.other);
      expect(TransitMode.fromName(null), TransitMode.other);
    });
  });

  test('Verlauf: neueste zuerst, ohne Duplikate, begrenzt', () {
    var list = <Stop>[];
    for (var i = 0; i < 12; i++) {
      list = pushRecent(list, Stop(id: '$i', name: 'S$i'));
    }
    expect(list, hasLength(maxRecentStops));
    expect(list.first.id, '11');
    list = pushRecent(list, const Stop(id: '8', name: 'S8'));
    expect(list.first.id, '8');
    expect(list.where((s) => s.id == '8'), hasLength(1));
  });

  group('Namensvergleich', () {
    test('vereinfacht Akzente und Satzzeichen', () {
      expect(normalizeStopName('Zürich, Bellevue'), 'zurich bellevue');
      expect(normalizeStopName('Genève-Aéroport'), 'geneve aeroport');
      expect(normalizeStopName('  Straße  '), 'strasse');
    });

    test('exakt vor Anfang vor Tippfehler', () {
      final exact = matchScore('Bern', 'bern')!;
      final prefix = matchScore('Bern', 'ber')!;
      final typo = matchScore('Zürich HB', 'zurch')!;
      expect(exact, lessThan(prefix));
      expect(prefix, lessThan(typo));
      expect(matchScore('Zürich, Bellevue', 'bellevue zür'), isNotNull);
    });

    test('kein Treffer', () {
      expect(matchScore('Bern', 'basel'), isNull);
      expect(matchScore('Bern', '   '), isNull);
      expect(matchScore('Bern', 'xyz'), isNull);
    });
  });
}
