import 'package:oevi/core/network/ojp_failure_mapper.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/features/transit/data/ojp_transit_gateway.dart';
import 'package:ojp_client/ojp_client.dart' as ojp;

/// Verbindungen über OJP 2.0 (`OJPTripRequest`).
class OjpJourneyPlanner implements JourneyPlanner {
  const new(this._client, {this._clock = DateTime.now});

  final ojp.OjpClient _client;
  final DateTime Function() _clock;

  @override
  Future<Result<JourneyResults>> plan({
    required ResolvedPlace from,
    required ResolvedPlace to,
    required JourneyTime time,
  }) async {
    final result = await guardOjp(
      () => _client.trips(
        _place(from),
        _place(to),
        time: time.at,
        arriveBy: time.arriveBy,
      ),
    );
    return result.map((r) => journeysFromOjp(r, _clock()));
  }

  static ojp.TripPlace _place(ResolvedPlace p) => p.stop != null
      ? ojp.TripPlace.stop(p.stop!.id, name: p.name)
      : ojp.TripPlace.at(
          ojp.GeoPosition(
            latitude: p.position!.latitude,
            longitude: p.position!.longitude,
          ),
          name: p.name,
        );
}

/// Übersetzt die Verbindungen. Störungen zählen wie bei den Abfahrten nur,
/// wenn sie Text haben und nicht vorbei sind.
JourneyResults journeysFromOjp(ojp.TripResults r, DateTime now) {
  final utc = now.toUtc();
  final disruptions = [
    for (final s in r.situations)
      if (s.isRelevantAt(utc)) disruptionFromOjp(s),
  ]..sort((a, b) => compareDisruptions(a, b, utc));
  final known = {for (final d in disruptions) d.id};
  return (
    journeys: [for (final t in r.trips) _journey(t, known)],
    disruptions: disruptions,
  );
}

Journey _journey(ojp.Trip t, Set<String> known) => Journey(
  id: t.id,
  legs: [for (final l in t.legs) _leg(l, known)],
  departure: t.effectiveDeparture,
  arrival: t.effectiveArrival,
  plannedDeparture: t.departure,
  plannedArrival: t.arrival,
);

JourneyLeg _leg(ojp.TripLeg l, Set<String> known) => switch (l) {
  ojp.RideLeg() => RideLeg(
    from: _stop(l.from),
    to: _stop(l.to),
    line: l.lineName,
    mode: modeFromOjp(l.mode),
    destination: l.destination,
    direction: l.direction,
    cancelled: l.cancelled,
    disruptionIds: [
      for (final id in l.situationRefs)
        if (known.contains(id)) id,
    ],
  ),
  ojp.WalkLeg() => WalkLeg(
    from: _stop(l.from),
    to: _stop(l.to),
    duration: l.duration,
  ),
};

JourneyStop _stop(ojp.TripStop s) => JourneyStop(
  name: s.name,
  stopId: s.stopRef == null ? null : stopIdOf(s.stopRef!),
  plannedTime: s.timetabledTime,
  estimatedTime: s.estimatedTime,
  plannedQuay: s.plannedQuay,
  estimatedQuay: s.estimatedQuay,
  notServiced: s.notServiced,
);
