import 'package:oevi/core/failure.dart';
import 'package:oevi/core/network/ojp_failure_mapper.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/domain/transit_gateway.dart';
import 'package:ojp_client/ojp_client.dart' as ojp;

/// Haltestellen und Abfahrten über OJP 2.0 (opentransportdata.swiss).
class OjpTransitGateway implements TransitGateway {
  const new(this._client);

  final ojp.OjpClient _client;

  @override
  Future<Result<List<Stop>>> searchStops(String query) async {
    if (query.trim().isEmpty) return const Result.ok([]);
    final result = await guardOjp(() => _client.searchStops(query));
    return result.map((stops) => [for (final s in stops) stopFromOjp(s)]);
  }

  @override
  Future<Result<List<Stop>>> stopsNear(
    GeoPoint position, {
    int radiusMeters = 1000,
  }) async {
    // Der Client rundet die Position vor dem Senden auf rund 100 m.
    final result = await guardOjp(
      () => _client.stopsNear(
        ojp.GeoPosition(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
        radiusMeters: radiusMeters,
        maxResults: 20,
      ),
    );
    return result.map((stops) => [for (final s in stops) stopFromOjp(s)]);
  }

  @override
  Future<Result<List<Departure>>> departures(String stopId) async {
    // Favoriten aus dem Demo-Fahrplan kennt die echte API nicht. Sie
    // meldet dafür nur „keine Abfahrten“; ehrlicher ist ein Fehler, und
    // das Kontingent bleibt geschont.
    if (stopId.startsWith(demoStopPrefix)) {
      return const Result.err(Failure.invalidData);
    }
    final result = await guardOjp(() => _client.departures(stopId));
    return result.map((list) => [for (final d in list) departureFromOjp(d)]);
  }
}

/// Präfix der Haltestellen, die es nur im Demo-Fahrplan gibt.
const String demoStopPrefix = 'demo:';

/// Übersetzt eine OJP-Haltestelle.
Stop stopFromOjp(ojp.StopPlace s) => Stop(
  id: s.id,
  name: s.name,
  latitude: s.position?.latitude,
  longitude: s.position?.longitude,
  modes: [for (final m in s.modes) modeFromOjp(m)],
);

/// Übersetzt eine OJP-Abfahrt.
Departure departureFromOjp(ojp.Departure d) => Departure(
  id: d.id,
  line: d.lineName,
  mode: modeFromOjp(d.mode),
  destination: d.destination,
  plannedTime: d.timetabledTime,
  estimatedTime: d.estimatedTime,
  plannedQuay: d.plannedQuay,
  estimatedQuay: d.estimatedQuay,
  cancelled: d.cancelled,
  hasDisruption: d.situationRefs.isNotEmpty,
);

/// Gleiche Namen auf beiden Seiten, darum über den Namen.
TransitMode modeFromOjp(ojp.TransportMode m) => TransitMode.fromName(m.name);
