import 'package:ojp_client/src/models/departure.dart';
import 'package:ojp_client/src/models/geo_position.dart';
import 'package:ojp_client/src/models/situation.dart';
import 'package:ojp_client/src/models/stop_place.dart';
import 'package:ojp_client/src/models/trip.dart';
import 'package:ojp_client/src/parsing/location_parser.dart';
import 'package:ojp_client/src/parsing/stop_event_parser.dart';
import 'package:ojp_client/src/parsing/trip_parser.dart';
import 'package:ojp_client/src/requests/ojp_request_builder.dart';
import 'package:ojp_client/src/transport/ojp_transport.dart';

/// Einfacher Zugang zu OJP 2.0: Haltestellen suchen und Abfahrten abrufen.
class OjpClient {
  /// Erstellt den Client.
  ///
  /// [coordinateDecimals] legt fest, wie stark Koordinaten vor dem Senden
  /// gerundet werden (Datenschutz, Standard 3 ≈ 100 m).
  new({
    required this._transport,
    OjpRequestBuilder? requestBuilder,
    this.language = 'de',
    this.coordinateDecimals = 3,
  }) : _builder = requestBuilder ?? OjpRequestBuilder();

  final OjpTransport _transport;
  final OjpRequestBuilder _builder;

  /// Bevorzugte Sprache für mehrsprachige Texte.
  final String language;

  /// Nachkommastellen für gesendete Koordinaten.
  final int coordinateDecimals;

  /// Sucht Haltestellen nach Namen. Leere Eingaben liefern `[]` ohne Anfrage.
  Future<List<StopPlace>> searchStops(
    String query, {
    int maxResults = 10,
  }) async {
    if (query.trim().isEmpty) return const [];
    final body = await _transport.send(
      _builder.locationsByName(
        query,
        maxResults: maxResults,
        language: language,
      ),
    );
    return parseLocationResponse(body, language: language);
  }

  /// Sucht Haltestellen in der Nähe. Die Position wird vorher gerundet.
  Future<List<StopPlace>> stopsNear(
    GeoPosition position, {
    int radiusMeters = 500,
    int maxResults = 10,
  }) async {
    final body = await _transport.send(
      _builder.locationsNear(
        position.rounded(coordinateDecimals),
        radiusMeters: radiusMeters,
        maxResults: maxResults,
        language: language,
      ),
    );
    return parseLocationResponse(body, language: language);
  }

  /// Nächste Abfahrten an [stopPlaceRef] ab [from] (Standard: jetzt).
  Future<List<Departure>> departures(
    String stopPlaceRef, {
    DateTime? from,
    int maxResults = 20,
  }) async => (await stopEvents(
    stopPlaceRef,
    from: from,
    maxResults: maxResults,
  )).departures;

  /// Abfahrten samt Störungsmeldungen (in [language]) an [stopPlaceRef].
  Future<StopEvents> stopEvents(
    String stopPlaceRef, {
    DateTime? from,
    int maxResults = 20,
  }) async {
    final body = await _transport.send(
      _builder.departures(
        stopPlaceRef,
        from: from,
        maxResults: maxResults,
        language: language,
      ),
    );
    return parseStopEvents(body, language: language);
  }

  /// Verbindungen von [origin] nach [destination]. Positionen werden vorher
  /// gerundet (Datenschutz).
  Future<TripResults> trips(
    TripPlace origin,
    TripPlace destination, {
    DateTime? time,
    bool arriveBy = false,
    int maxResults = 5,
  }) async {
    TripPlace round(TripPlace p) => p.position == null
        ? p
        : TripPlace.at(p.position!.rounded(coordinateDecimals), name: p.name);
    final body = await _transport.send(
      _builder.trips(
        round(origin),
        round(destination),
        time: time,
        arriveBy: arriveBy,
        maxResults: maxResults,
        language: language,
      ),
    );
    return parseTripResponse(body, language: language);
  }
}
