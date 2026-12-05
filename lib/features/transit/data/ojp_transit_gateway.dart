import 'package:oevi/core/failure.dart';
import 'package:oevi/core/network/ojp_failure_mapper.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_repository.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/domain/transit_gateway.dart';
import 'package:ojp_client/ojp_client.dart' as ojp;

/// Haltestellen und Abfahrten über OJP 2.0 (opentransportdata.swiss).
class OjpTransitGateway implements TransitGateway {
  const new(this._client, {this._clock = DateTime.now});

  final ojp.OjpClient _client;
  final DateTime Function() _clock;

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
  Future<Result<StopDepartures>> departures(String stopId) async {
    // Favoriten aus dem Demo-Fahrplan kennt die echte API nicht. Sie
    // meldet dafür nur „keine Abfahrten“; ehrlicher ist ein Fehler, und
    // das Kontingent bleibt geschont.
    if (stopId.startsWith(demoStopPrefix)) {
      return const Result.err(Failure.invalidData);
    }
    final result = await guardOjp(() => _client.stopEvents(stopId));
    return result.map((events) => stopDeparturesFromOjp(events, _clock()));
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

/// Übersetzt Abfahrten und Meldungen. Nur Meldungen mit Text, die nicht
/// schon vorbei sind, zählen – echte Antworten verweisen sonst z. B. bei
/// jeder Abfahrt auf eine abgelaufene Meldung ohne Text. Eine Abfahrt trägt
/// eine Meldung nur, wenn diese zur Abfahrtszeit gilt (geplante Bauarbeiten
/// am Wochenende markieren keine Abfahrt von heute).
StopDepartures stopDeparturesFromOjp(ojp.StopEvents events, DateTime now) {
  final utc = now.toUtc();
  final disruptions = [
    for (final s in events.situations)
      if (s.isRelevantAt(utc)) disruptionFromOjp(s),
  ]..sort((a, b) => compareDisruptions(a, b, utc));
  final byId = {for (final d in disruptions) d.id: d};
  return (
    departures: [
      for (final d in events.departures)
        departureFromOjp(
          d,
          relevant: {
            for (final id in d.situationRefs)
              if (byId[id]?.isActiveAt(d.estimatedTime ?? d.timetabledTime) ??
                  false)
                id,
          },
        ),
    ],
    disruptions: disruptions,
  );
}

/// Übersetzt eine OJP-Störungsmeldung.
Disruption disruptionFromOjp(ojp.Situation s) => Disruption(
  id: s.id,
  title: s.summary ?? '',
  cause: DisruptionCause.classify(s.cause, s.reason),
  planned: s.planned,
  severe: switch (s.severity?.toLowerCase()) {
    'severe' || 'verysevere' => true,
    _ => false,
  },
  validity: [for (final p in s.validity) (start: p.start, end: p.end)],
  reason: s.reason,
  description: s.description,
  consequence: s.consequence,
  recommendation: s.recommendation,
  duration: s.duration,
  lines: s.affectedLines,
  stops: s.affectedStops,
);

/// Übersetzt eine OJP-Abfahrt. Störungen zählen nur, wenn ihre Kennung in
/// [relevant] steht (`null` = alle).
Departure departureFromOjp(ojp.Departure d, {Set<String>? relevant}) =>
    Departure(
      id: d.id,
      line: d.lineName,
      mode: modeFromOjp(d.mode),
      destination: d.destination,
      direction: d.direction,
      plannedTime: d.timetabledTime,
      estimatedTime: d.estimatedTime,
      plannedQuay: d.plannedQuay,
      estimatedQuay: d.estimatedQuay,
      cancelled: d.cancelled,
      disruptionIds: [
        for (final id in d.situationRefs)
          if (relevant == null || relevant.contains(id)) id,
      ],
    );

/// Gleiche Namen auf beiden Seiten, darum über den Namen.
TransitMode modeFromOjp(ojp.TransportMode m) => TransitMode.fromName(m.name);
