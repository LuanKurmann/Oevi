import 'package:ojp_client/src/models/departure.dart';
import 'package:ojp_client/src/models/ojp_exception.dart';
import 'package:ojp_client/src/models/transport_mode.dart';
import 'package:ojp_client/src/xml/xml_helpers.dart';
import 'package:xml/xml.dart';

/// Parst Antworten auf `OJPStopEventRequest` zu einer nach Abfahrtszeit
/// sortierten Liste.
///
/// Unvollständige Einträge (ohne Fahrt-Referenz oder Fahrplanzeit) werden
/// übersprungen statt die ganze Antwort zu verwerfen.
List<Departure> parseStopEventResponse(String body, {String language = 'de'}) {
  final doc = parseOjpDocument(body);
  final delivery = doc.rootElement
      .descendantsNamed('OJPStopEventDelivery')
      .firstOrNull;
  if (delivery == null) {
    throw const OjpParseException('OJPStopEventDelivery fehlt');
  }
  if (checkDelivery(delivery) == DeliveryStatus.noResults) return const [];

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
  return departures;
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

  final lineName =
      service.localizedText([
        'PublishedServiceName', // OJP 2.0
        'PublishedLineName', // OJP 1.0
      ], language: language) ??
      shortName ??
      '';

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

bool _isTrue(String? v) => v?.toLowerCase() == 'true';
