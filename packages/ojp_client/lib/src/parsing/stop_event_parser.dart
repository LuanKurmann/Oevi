import 'package:ojp_client/src/models/departure.dart';
import 'package:ojp_client/src/models/ojp_exception.dart';
import 'package:ojp_client/src/models/situation.dart';
import 'package:ojp_client/src/models/transport_mode.dart';
import 'package:ojp_client/src/parsing/situation_parser.dart';
import 'package:ojp_client/src/xml/xml_helpers.dart';
import 'package:xml/xml.dart';

/// Parst Antworten auf `OJPStopEventRequest` zu einer nach Abfahrtszeit
/// sortierten Liste.
///
/// Unvollständige Einträge (ohne Fahrt-Referenz oder Fahrplanzeit) werden
/// übersprungen statt die ganze Antwort zu verwerfen.
List<Departure> parseStopEventResponse(String body, {String language = 'de'}) =>
    parseStopEvents(body, language: language).departures;

/// Wie [parseStopEventResponse], zusätzlich mit den Störungsmeldungen aus
/// dem `StopEventResponseContext`.
StopEvents parseStopEvents(String body, {String language = 'de'}) {
  final doc = parseOjpDocument(body);
  final delivery = doc.rootElement
      .descendantsNamed('OJPStopEventDelivery')
      .firstOrNull;
  if (delivery == null) {
    throw const OjpParseException('OJPStopEventDelivery fehlt');
  }
  if (checkDelivery(delivery) == DeliveryStatus.noResults) {
    return const StopEvents(departures: []);
  }

  final departures = <Departure>[];
  final seen = <String>{};
  for (final result in delivery.childrenNamed('StopEventResult')) {
    final event = result.child('StopEvent');
    if (event == null) continue;
    final d = _parseStopEvent(event, language);
    if (d != null && seen.add(d.id)) departures.add(d);
  }
  departures.sort((a, b) {
    final byTime = a.timetabledTime.compareTo(b.timetabledTime);
    return byTime != 0 ? byTime : a.lineName.compareTo(b.lineName);
  });
  return StopEvents(
    departures: departures,
    situations: parseSituations(delivery, language: language),
  );
}

Departure? _parseStopEvent(XmlElement event, String language) {
  final call = event.child('ThisCall')?.child('CallAtStop');
  final service = event.child('Service');
  if (call == null || service == null) return null;

  final departure = call.child('ServiceDeparture');
  final timetabled = parseOjpTime(departure?.childText('TimetabledTime'));
  final journeyRef = service.childText('JourneyRef');
  if (timetabled == null || journeyRef == null) return null;

  final modeEl = service.child('Mode');
  final shortName = modeEl?.localizedText(['ShortName'], language: language);
  final mode = TransportMode.fromOjp(
    ptMode: modeEl?.childText('PtMode'),
    submode: modeEl?.submodeText,
    shortName: shortName,
  );

  final lineName = displayLineName(
    published: service.localizedText([
      'PublishedServiceName', // OJP 2.0
      'PublishedLineName', // OJP 1.0
    ], language: language),
    shortName: shortName,
    mode: mode,
  );

  final destination =
      service.localizedText(['DestinationText'], language: language) ?? '';

  final cancelled =
      _isTrue(service.childText('Cancelled')) ||
      _isTrue(call.childText('NotServicedStop'));

  return Departure(
    journeyRef: journeyRef,
    operatingDayRef: service.childText('OperatingDayRef'),
    lineName: lineName,
    lineRef: service.childText('LineRef'),
    direction: _nonEmpty(service.childText('DirectionRef')),
    mode: mode,
    destination: destination,
    timetabledTime: timetabled,
    estimatedTime: parseOjpTime(departure?.childText('EstimatedTime')),
    plannedQuay: call.localizedText([
      'PlannedQuay', // OJP 2.0
      'PlannedBay', // OJP 1.0
    ], language: language),
    estimatedQuay: call.localizedText([
      'EstimatedQuay',
      'EstimatedBay',
    ], language: language),
    cancelled: cancelled,
    situationRefs: [
      for (final n in service.descendantsNamed('SituationNumber'))
        if (n.innerText.trim().isNotEmpty) n.innerText.trim(),
    ],
  );
}

String? _nonEmpty(String? s) {
  final t = s?.trim();
  return t == null || t.isEmpty ? null : t;
}

/// Anzeigename einer Linie.
///
/// Bei Schiffen und Bergbahnen liefert opentransportdata.swiss als
/// `PublishedServiceName` eine interne Nummer (z. B. `3600` für ein Schiff
/// auf dem Vierwaldstättersee). Dann zeigt Övi wie die Anzeigetafeln die
/// Produktkategorie (`BAT`, `FUN`, `GB`, `CC`).
String displayLineName({
  required String? published,
  required String? shortName,
  required TransportMode mode,
}) {
  final internalNumber =
      published != null &&
      _internalNumberModes.contains(mode) &&
      RegExp(r'^\d+$').hasMatch(published);
  if (internalNumber && shortName != null) return shortName;
  return published ?? shortName ?? '';
}

const Set<TransportMode> _internalNumberModes = {
  TransportMode.ship,
  TransportMode.cablecar,
  TransportMode.funicular,
  TransportMode.cogwheel,
};

bool _isTrue(String? v) => v?.toLowerCase() == 'true';
