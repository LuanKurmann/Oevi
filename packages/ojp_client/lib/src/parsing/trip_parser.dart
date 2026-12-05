import 'package:ojp_client/src/models/ojp_exception.dart';
import 'package:ojp_client/src/models/transport_mode.dart';
import 'package:ojp_client/src/models/trip.dart';
import 'package:ojp_client/src/parsing/situation_parser.dart';
import 'package:ojp_client/src/parsing/stop_event_parser.dart';
import 'package:ojp_client/src/xml/xml_helpers.dart';
import 'package:xml/xml.dart';

/// Parst Antworten auf `OJPTripRequest`. Verbindungen ohne Fahrt oder mit
/// unvollständigen Teilstücken werden übersprungen.
TripResults parseTripResponse(String body, {String language = 'de'}) {
  final doc = parseOjpDocument(body);
  final delivery = doc.rootElement
      .descendantsNamed('OJPTripDelivery')
      .firstOrNull;
  if (delivery == null) {
    throw const OjpParseException('OJPTripDelivery fehlt');
  }
  if (checkDelivery(delivery) == DeliveryStatus.noResults) {
    return const TripResults(trips: []);
  }
  final trips = <Trip>[];
  final seen = <String>{};
  for (final result in delivery.childrenNamed('TripResult')) {
    final el = result.child('Trip');
    if (el == null) continue;
    final trip = _parseTrip(el, language);
    if (trip == null) continue;
    // Gleiche Verbindung (gleiche Fahrten) nur einmal.
    final key = [
      for (final r in trip.rides) '${r.journeyRef}|${r.from.stopRef}',
    ].join(',');
    if (seen.add(key)) trips.add(trip);
  }
  trips.sort((a, b) => a.departure.compareTo(b.departure));
  return TripResults(
    trips: trips,
    situations: parseSituations(delivery, language: language),
  );
}

Trip? _parseTrip(XmlElement el, String language) {
  final legs = <TripLeg>[];
  for (final leg in el.childrenNamed('Leg')) {
    final parsed = _parseLeg(leg, language);
    if (parsed == null) return null;
    legs.add(parsed);
  }
  if (legs.isEmpty) return null;
  // Start und Ende der Verbindung für reine Fusswege.
  final start = parseOjpTime(el.childText('StartTime'));
  final end = parseOjpTime(el.childText('EndTime'));
  if (legs.every((l) => l is WalkLeg) && start != null) {
    final first = legs.first as WalkLeg;
    final last = legs.last as WalkLeg;
    legs
      ..[0] = WalkLeg(
        from: _withTime(first.from, start),
        to: first.to,
        duration: first.duration,
      )
      ..[legs.length - 1] = WalkLeg(
        from: legs.length == 1 ? _withTime(first.from, start) : last.from,
        to: end == null ? last.to : _withTime(last.to, end),
        duration: last.duration,
      );
  }
  return Trip(id: el.childText('Id') ?? '', legs: legs);
}

TripStop _withTime(TripStop s, DateTime t) =>
    TripStop(name: s.name, stopRef: s.stopRef, timetabledTime: t);

TripLeg? _parseLeg(XmlElement leg, String language) {
  final timed = leg.child('TimedLeg');
  if (timed != null) return _parseRide(timed, language);
  final walk = leg.child('TransferLeg') ?? leg.child('ContinuousLeg');
  if (walk == null) return null;
  final duration =
      parseOjpDuration(walk.childText('Duration')) ??
      parseOjpDuration(leg.childText('Duration')) ??
      Duration.zero;
  TripStop end(String name) {
    final e = walk.child(name);
    return TripStop(
      name:
          e?.localizedText(['Name', 'LocationName'], language: language) ?? '',
      stopRef: e?.childText('StopPointRef') ?? e?.childText('StopPlaceRef'),
    );
  }

  return WalkLeg(from: end('LegStart'), to: end('LegEnd'), duration: duration);
}

RideLeg? _parseRide(XmlElement timed, String language) {
  final board = timed.child('LegBoard');
  final alight = timed.child('LegAlight');
  final service = timed.child('Service');
  if (board == null || alight == null || service == null) return null;

  TripStop stop(XmlElement e, String timesName) {
    final times = e.child(timesName);
    return TripStop(
      name:
          e.localizedText([
            'StopPointName',
            'StopPlaceName',
          ], language: language) ??
          '',
      stopRef: e.childText('StopPointRef') ?? e.childText('StopPlaceRef'),
      timetabledTime: parseOjpTime(times?.childText('TimetabledTime')),
      estimatedTime: parseOjpTime(times?.childText('EstimatedTime')),
      plannedQuay: e.localizedText(['PlannedQuay'], language: language),
      estimatedQuay: e.localizedText(['EstimatedQuay'], language: language),
      notServiced: e.childText('NotServicedStop')?.toLowerCase() == 'true',
    );
  }

  final from = stop(board, 'ServiceDeparture');
  final to = stop(alight, 'ServiceArrival');
  if (from.timetabledTime == null || to.timetabledTime == null) return null;

  final modeEl = service.child('Mode');
  final shortName = modeEl?.localizedText(['ShortName'], language: language);
  final mode = TransportMode.fromOjp(
    ptMode: modeEl?.childText('PtMode'),
    submode: modeEl?.submodeText,
    shortName: shortName,
  );
  return RideLeg(
    from: from,
    to: to,
    lineName: displayLineName(
      published:
          service.localizedText(['PublishedServiceName'], language: language) ??
          service.childText('PublicCode'),
      shortName: shortName,
      mode: mode,
    ),
    mode: mode,
    destination:
        service.localizedText(['DestinationText'], language: language) ?? '',
    journeyRef: service.childText('JourneyRef'),
    lineRef: service.childText('LineRef'),
    direction: service.childText('DirectionRef'),
    cancelled: service.childText('Cancelled')?.toLowerCase() == 'true',
    situationRefs: [
      for (final n in service.descendantsNamed('SituationNumber'))
        if (n.innerText.trim().isNotEmpty) n.innerText.trim(),
    ],
  );
}

/// Parst eine ISO-8601-Dauer wie `PT1H19M` oder `PT45S`; ungültig → `null`.
Duration? parseOjpDuration(String? value) {
  if (value == null) return null;
  final m = RegExp(
    r'^P(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+(?:\.\d+)?)S)?)?$',
  ).firstMatch(value.trim());
  if (m == null || value.trim() == 'P' || value.trim() == 'PT') return null;
  int n(int i) => int.tryParse(m.group(i) ?? '') ?? 0;
  final seconds = double.tryParse(m.group(4) ?? '') ?? 0;
  return Duration(
    days: n(1),
    hours: n(2),
    minutes: n(3),
    milliseconds: (seconds * 1000).round(),
  );
}
