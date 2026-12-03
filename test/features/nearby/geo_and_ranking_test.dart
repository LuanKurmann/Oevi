import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/nearby/domain/nearby_stop.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';

void main() {
  const hb = GeoPoint(47.37818, 8.54021);
  const bern = GeoPoint(46.94883, 7.43913);

  group('GeoPoint', () {
    test('Luftlinie Zürich HB – Bern ≈ 95 km', () {
      expect(hb.distanceTo(bern), closeTo(95500, 1000));
      expect(hb.distanceTo(hb), 0);
    });

    test('Richtung: Bern liegt südwestlich, Norden ist 0°', () {
      expect(hb.bearingTo(bern), closeTo(240, 5));
      expect(
        const GeoPoint(47, 8).bearingTo(const GeoPoint(47.1, 8)),
        closeTo(0, 0.01),
      );
      expect(
        const GeoPoint(47, 8).bearingTo(const GeoPoint(47, 8.1)),
        closeTo(90, 0.1),
      );
    });

    test('Rundung auf 3 Stellen (Datenschutz, ≈ 100 m)', () {
      const exact = GeoPoint(47.3771849, 8.5402123);
      expect(exact.rounded(), const GeoPoint(47.377, 8.54));
      expect(exact.distanceTo(exact.rounded()), lessThan(100));
    });

    test('Gleichheit und Text', () {
      expect(const GeoPoint(1, 2), const GeoPoint(1, 2));
      expect(const GeoPoint(1, 2).hashCode, const GeoPoint(1, 2).hashCode);
      expect(const GeoPoint(1, 2), isNot(const GeoPoint(2, 1)));
      expect(const GeoPoint(1, 2).toString(), 'GeoPoint(1.0, 2.0)');
    });

    test('Stop.position', () {
      expect(
        const Stop(id: 'a', name: 'A', latitude: 1, longitude: 2).position,
        const GeoPoint(1, 2),
      );
      expect(const Stop(id: 'a', name: 'A').position, isNull);
    });
  });

  group('rankNearby', () {
    const near = Stop(
      id: 'n',
      name: 'Nah',
      latitude: 47.3785,
      longitude: 8.5402,
    );
    const far = Stop(
      id: 'f',
      name: 'Fern',
      latitude: 47.3900,
      longitude: 8.5402,
    );
    const nowhere = Stop(id: 'x', name: 'Ohne Position');

    test('sortiert nach Entfernung, ohne Position und Doppelte weg', () {
      final ranked = rankNearby(hb, [far, nowhere, near, near]);
      expect(ranked.map((n) => n.stop.id), ['n', 'f']);
      expect(ranked.first.distanceMeters, closeTo(36, 2));
      // Genau nördlich (ein Hauch westlich): knapp unter 360°.
      expect(ranked.last.bearing, closeTo(360, 0.5));
      expect(rankNearby(hb, [far, near], max: 1).single.stop, near);
      expect(rankNearby(hb, const []), isEmpty);
    });

    test('Gehzeit, Gleichheit und Text', () {
      final n = rankNearby(hb, [near]).single;
      expect(n.walkingMinutes, 1);
      const walk = NearbyStop(stop: far, distanceMeters: 800, bearing: 0);
      expect(walk.walkingMinutes, 13);
      expect(
        const NearbyStop(
          stop: far,
          distanceMeters: 0,
          bearing: 0,
        ).walkingMinutes,
        1,
      );
      expect(
        walk,
        const NearbyStop(stop: far, distanceMeters: 800, bearing: 0),
      );
      expect(walk.hashCode, isNot(n.hashCode));
      expect(walk.toString(), 'NearbyStop(Fern, 800 m)');
    });
  });

  test('displayDistance', () {
    expect(displayDistance(3), (meters: 10, kilometers: null));
    expect(displayDistance(124), (meters: 120, kilometers: null));
    expect(displayDistance(994), (meters: 990, kilometers: null));
    expect(displayDistance(995), (meters: null, kilometers: 1.0));
    expect(displayDistance(1449), (meters: null, kilometers: 1.4));
    expect(displayDistance(23456), (meters: null, kilometers: 23.0));
  });

  test('LocationPermission und LocationException', () {
    expect(LocationPermission.fromName('granted'), LocationPermission.granted);
    expect(
      LocationPermission.fromName('quatsch'),
      LocationPermission.notDetermined,
    );
    expect(LocationPermission.fromName(null), LocationPermission.notDetermined);
    expect(LocationPermission.values.where((p) => p.isGranted), [
      LocationPermission.approximate,
      LocationPermission.granted,
    ]);
    expect(
      const LocationException(LocationProblem.timeout).toString(),
      'LocationException(timeout)',
    );
  });
}
