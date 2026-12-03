import 'package:ojp_client/src/models/geo_position.dart';
import 'package:ojp_client/src/models/ojp_exception.dart';
import 'package:ojp_client/src/models/stop_place.dart';
import 'package:ojp_client/src/models/transport_mode.dart';
import 'package:ojp_client/src/xml/xml_helpers.dart';
import 'package:xml/xml.dart';

/// Parst Antworten auf `OJPLocationInformationRequest`.
List<StopPlace> parseLocationResponse(String body, {String language = 'de'}) {
  final doc = parseOjpDocument(body);
  final delivery = doc.rootElement
      .descendantsNamed('OJPLocationInformationDelivery')
      .firstOrNull;
  if (delivery == null) {
    throw const OjpParseException('OJPLocationInformationDelivery fehlt');
  }
  if (checkDelivery(delivery) == DeliveryStatus.noResults) return const [];

  final result = <StopPlace>[];
  final seen = <String>{};
  for (final placeResult in delivery.childrenNamed('PlaceResult')) {
    final stop = _parsePlaceResult(placeResult, language);
    if (stop != null && seen.add(stop.id)) result.add(stop);
  }
  return result;
}

StopPlace? _parsePlaceResult(XmlElement placeResult, String language) {
  final place = placeResult.child('Place');
  if (place == null) return null;
  final stopPlace = place.child('StopPlace');
  if (stopPlace == null) return null; // Adressen/POIs ignorieren

  final id = stopPlace.childText('StopPlaceRef');
  final name =
      stopPlace.localizedText(['StopPlaceName'], language: language) ??
      place.localizedText(['Name'], language: language);
  if (id == null || name == null) return null;

  return StopPlace(
    id: id,
    name: name,
    position: _parsePosition(place.child('GeoPosition')),
    modes: _parseModes(place),
    probability: double.tryParse(placeResult.childText('Probability') ?? ''),
  );
}

GeoPosition? _parsePosition(XmlElement? geo) {
  if (geo == null) return null;
  final lat = double.tryParse(geo.childText('Latitude') ?? '');
  final lon = double.tryParse(geo.childText('Longitude') ?? '');
  if (lat == null || lon == null) return null;
  return GeoPosition.tryCreate(latitude: lat, longitude: lon);
}

List<TransportMode> _parseModes(XmlElement place) {
  final modes = <TransportMode>[];
  for (final m in place.childrenNamed('Mode')) {
    final mode = TransportMode.fromOjp(
      ptMode: m.childText('PtMode'),
      submode: m.submodeText,
    );
    if (!modes.contains(mode)) modes.add(mode);
  }
  return modes;
}
