import 'package:ojp_client/src/models/geo_position.dart';
import 'package:ojp_client/src/models/trip.dart';
import 'package:ojp_client/src/xml/xml_helpers.dart';
import 'package:xml/xml.dart';

/// Erzeugt OJP-2.0-Anfragen als XML.
class OjpRequestBuilder {
  /// Erstellt den Builder.
  ///
  /// [requestorRef] identifiziert die App gegenüber der API (keine
  /// personenbezogenen Daten!). [clock] ist für Tests austauschbar.
  new({this.requestorRef = 'Oevi', DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  /// Kennung der App gegenüber der API.
  final String requestorRef;
  final DateTime Function() _clock;

  /// Maximale Trefferzahl pro Anfrage.
  static const int maxResultsLimit = 100;

  /// Maximaler Suchradius in Metern.
  static const int maxRadiusMeters = 5000;

  /// Haltestellensuche per Name.
  String locationsByName(
    String query, {
    int maxResults = 10,
    String? language,
  }) {
    final q = query.trim();
    if (q.isEmpty) {
      throw ArgumentError.value(query, 'query', 'darf nicht leer sein');
    }
    _checkResults(maxResults);
    return _envelope('OJPLocationInformationRequest', (b) {
      b.element(
        'InitialInput',
        nest: () {
          b.element('Name', nest: q);
        },
      );
      _stopRestrictions(b, maxResults);
    }, language: language);
  }

  /// Haltestellen im Umkreis von [radiusMeters] um [position].
  ///
  /// Die Position wird unverändert übertragen; das Runden übernimmt der
  /// `OjpClient` (Datenschutz).
  String locationsNear(
    GeoPosition position, {
    int radiusMeters = 500,
    int maxResults = 10,
    String? language,
  }) {
    RangeError.checkValueInInterval(
      radiusMeters,
      1,
      maxRadiusMeters,
      'radiusMeters',
    );
    _checkResults(maxResults);
    return _envelope('OJPLocationInformationRequest', (b) {
      b.element(
        'InitialInput',
        nest: () {
          b.element(
            'GeoRestriction',
            nest: () {
              b.element(
                'Circle',
                nest: () {
                  b
                    ..element(
                      'Center',
                      nest: () {
                        b
                          ..element(
                            'siri:Longitude',
                            nest: _coord(position.longitude),
                          )
                          ..element(
                            'siri:Latitude',
                            nest: _coord(position.latitude),
                          );
                      },
                    )
                    ..element('Radius', nest: radiusMeters.toString());
                },
              );
            },
          );
        },
      );
      _stopRestrictions(b, maxResults);
    }, language: language);
  }

  /// Abfahrten an der Haltestelle [stopPlaceRef] ab [from] (Standard: jetzt).
  String departures(
    String stopPlaceRef, {
    DateTime? from,
    int maxResults = 20,
    bool realtime = true,
    String? language,
  }) {
    final ref = stopPlaceRef.trim();
    if (ref.isEmpty) {
      throw ArgumentError.value(
        stopPlaceRef,
        'stopPlaceRef',
        'darf nicht leer sein',
      );
    }
    _checkResults(maxResults);
    final time = (from ?? _clock()).toUtc();
    return _envelope('OJPStopEventRequest', (b) {
      b
        ..element(
          'Location',
          nest: () {
            b
              ..element(
                'PlaceRef',
                nest: () {
                  b.element('siri:StopPointRef', nest: ref);
                },
              )
              ..element('DepArrTime', nest: formatOjpTimestamp(time));
          },
        )
        ..element(
          'Params',
          nest: () {
            b
              ..element('NumberOfResults', nest: maxResults.toString())
              ..element('StopEventType', nest: 'departure')
              ..element('IncludePreviousCalls', nest: 'false')
              ..element('IncludeOnwardCalls', nest: 'false')
              ..element('UseRealtimeData', nest: realtime ? 'full' : 'none');
          },
        );
    }, language: language);
  }

  /// Höchstzahl Verbindungen je Anfrage.
  static const int maxTrips = 10;

  /// Verbindungen von [origin] nach [destination], ab [time] (Standard:
  /// jetzt) oder mit Ankunft bis [time] ([arriveBy]).
  String trips(
    TripPlace origin,
    TripPlace destination, {
    DateTime? time,
    bool arriveBy = false,
    int maxResults = 5,
    bool realtime = true,
    String? language,
  }) {
    RangeError.checkValueInInterval(maxResults, 1, maxTrips, 'maxResults');
    final when = formatOjpTimestamp((time ?? _clock()).toUtc());
    void place(XmlBuilder b, String name, TripPlace p, {required bool timed}) {
      b.element(
        name,
        nest: () {
          b.element(
            'PlaceRef',
            nest: () {
              final ref = p.stopRef?.trim();
              if (ref != null && ref.isNotEmpty) {
                b.element('StopPlaceRef', nest: ref);
              } else if (p.position case final pos?) {
                b.element(
                  'GeoPosition',
                  nest: () {
                    b
                      ..element('siri:Longitude', nest: _coord(pos.longitude))
                      ..element('siri:Latitude', nest: _coord(pos.latitude));
                  },
                );
              } else {
                throw ArgumentError.value(p.name, name, 'ohne Ort');
              }
              b.element(
                'Name',
                nest: () {
                  b.element('Text', nest: p.name);
                },
              );
            },
          );
          if (timed) b.element('DepArrTime', nest: when);
        },
      );
    }

    return _envelope('OJPTripRequest', (b) {
      place(b, 'Origin', origin, timed: !arriveBy);
      place(b, 'Destination', destination, timed: arriveBy);
      b.element(
        'Params',
        nest: () {
          b
            ..element('NumberOfResults', nest: maxResults.toString())
            ..element('IncludeTrackSections', nest: 'false')
            ..element('IncludeLegProjection', nest: 'false')
            ..element('IncludeIntermediateStops', nest: 'false')
            ..element(
              'UseRealtimeData',
              nest: realtime ? 'explanatory' : 'none',
            );
        },
      );
    }, language: language);
  }

  /// [language] (z. B. `fr`) steuert die Sprache der Texte, vor allem der
  /// Störungsmeldungen. Ohne Angabe antwortet die API auf Deutsch.
  String _envelope(
    String requestName,
    void Function(XmlBuilder) body, {
    String? language,
  }) {
    final now = formatOjpTimestamp(_clock());
    final b = XmlBuilder()..processing('xml', 'version="1.0" encoding="UTF-8"');
    b.element(
      'OJP',
      attributes: {
        'xmlns': ojpNamespace,
        'xmlns:siri': siriNamespace,
        'version': '2.0',
      },
      nest: () {
        b.element(
          'OJPRequest',
          nest: () {
            b.element(
              'siri:ServiceRequest',
              nest: () {
                if (language != null && language.trim().isNotEmpty) {
                  b.element(
                    'siri:ServiceRequestContext',
                    nest: () {
                      b.element('siri:Language', nest: language.trim());
                    },
                  );
                }
                b
                  ..element('siri:RequestTimestamp', nest: now)
                  ..element('siri:RequestorRef', nest: requestorRef)
                  ..element(
                    requestName,
                    nest: () {
                      b.element('siri:RequestTimestamp', nest: now);
                      body(b);
                    },
                  );
              },
            );
          },
        );
      },
    );
    return b.buildDocument().toXmlString(pretty: true);
  }

  void _stopRestrictions(XmlBuilder b, int maxResults) {
    b.element(
      'Restrictions',
      nest: () {
        b
          ..element('Type', nest: 'stop')
          ..element('NumberOfResults', nest: maxResults.toString());
      },
    );
  }

  void _checkResults(int maxResults) => RangeError.checkValueInInterval(
    maxResults,
    1,
    maxResultsLimit,
    'maxResults',
  );

  static String _coord(double v) => v.toStringAsFixed(6);
}

/// Formatiert einen Zeitpunkt als UTC-Zeitstempel ohne Millisekunden,
/// z. B. `2026-12-03T07:12:00Z`.
String formatOjpTimestamp(DateTime time) {
  final s = time.toUtc().toIso8601String();
  final dot = s.indexOf('.');
  return dot == -1 ? s : '${s.substring(0, dot)}Z';
}
