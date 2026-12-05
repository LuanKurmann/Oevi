import 'package:ojp_client/ojp_client.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

import 'helpers/fixtures.dart';
import 'ojp_client_test.dart' show FakeTransport;

void main() {
  final now = DateTime.utc(2026, 12, 5, 17, 45);
  const fischermaetteli = TripPlace.stop(
    'ch:1:sloid:90014',
    name: 'Bern, Fischermätteli',
  );
  const zuerich = TripPlace.stop('ch:1:sloid:3000', name: 'Zürich HB');
  final here = TripPlace.at(
    GeoPosition(latitude: 46.947123, longitude: 7.444456),
    name: 'Mein Standort',
  );

  group('Anfrage', () {
    final builder = OjpRequestBuilder(clock: () => now);

    String text(XmlDocument d, String name) =>
        d.descendantElements.firstWhere((e) => e.localName == name).innerText;

    test('Abfahrt ab Haltestelle, Zeit beim Start', () {
      final doc = XmlDocument.parse(
        builder.trips(fischermaetteli, zuerich, language: 'fr'),
      );
      final origin = doc.descendantElements.firstWhere(
        (e) => e.localName == 'Origin',
      );
      expect(origin.toXmlString(), contains('ch:1:sloid:90014'));
      expect(origin.toXmlString(), contains('2026-12-05T17:45:00Z'));
      expect(
        doc.descendantElements
            .firstWhere((e) => e.localName == 'Destination')
            .toXmlString(),
        isNot(contains('DepArrTime')),
      );
      expect(text(doc, 'NumberOfResults'), '5');
      expect(text(doc, 'UseRealtimeData'), 'explanatory');
      expect(text(doc, 'Language'), 'fr');
    });

    test('Ankunft, Position, ohne Echtzeit', () {
      final doc = XmlDocument.parse(
        builder.trips(
          here,
          zuerich,
          time: DateTime.utc(2026, 12, 6, 8),
          arriveBy: true,
          realtime: false,
          maxResults: 3,
        ),
      );
      final dest = doc.descendantElements
          .firstWhere((e) => e.localName == 'Destination')
          .toXmlString();
      expect(dest, contains('2026-12-06T08:00:00Z'));
      expect(text(doc, 'Longitude'), '7.444456');
      expect(text(doc, 'UseRealtimeData'), 'none');
    });

    test('ungültige Werte', () {
      expect(
        () => builder.trips(fischermaetteli, zuerich, maxResults: 11),
        throwsRangeError,
      );
      expect(
        () => builder.trips(const TripPlace.stop(' ', name: 'leer'), zuerich),
        throwsArgumentError,
      );
    });
  });

  group('Client', () {
    test('rundet die Position und liest die Antwort', () async {
      final transport = FakeTransport(fixture('real_trip_geo_arrive.xml'));
      final client = OjpClient(
        transport: transport,
        requestBuilder: OjpRequestBuilder(clock: () => now),
      );
      final result = await client.trips(here, zuerich, arriveBy: true);
      expect(transport.requests.single, contains('7.444000'));
      expect(transport.requests.single, isNot(contains('7.444456')));
      expect(result.trips, hasLength(5));
      // Haltestellen bleiben unverändert.
      await client.trips(fischermaetteli, zuerich);
      expect(transport.requests.last, contains('ch:1:sloid:90014'));
    });
  });

  group('echte Antworten', () {
    test('Fischermätteli → Zürich HB: Bus, Fussweg, Zug, Störung', () {
      final r = parseTripResponse(
        fixture('real_trip_fischermaetteli_zuerich.xml'),
      );
      expect(r.trips, hasLength(4));
      expect(r.situations.single.id, startsWith('ch:1:sstid:100001:'));

      final t = r.trips.first;
      expect(t.transfers, 1);
      expect(t.departure, DateTime.utc(2026, 12, 5, 17, 48));
      expect(t.arrival, DateTime.utc(2026, 12, 5, 18, 58));
      expect(t.effectiveDeparture, DateTime.utc(2026, 12, 5, 17, 48, 48));
      expect(t.duration.inMinutes, 68);
      expect(t.hasCancellation, isFalse);

      final bus = t.legs[0] as RideLeg;
      expect(bus.lineName, '17');
      expect(bus.mode, TransportMode.bus);
      expect(bus.destination, 'Bern Bahnhof');
      expect(bus.direction, isNotNull);
      expect(bus.from.name, 'Bern, Fischermätteli');
      expect(bus.from.delay, const Duration(seconds: 48));
      expect(bus.from.effectiveQuay, 'D');
      expect(bus.from.isQuayChange, isFalse);
      expect(bus.duration.inMinutes, greaterThan(0));

      final walk = t.legs[1] as WalkLeg;
      expect(walk.duration, const Duration(minutes: 6));
      expect((walk.from.name, walk.to.name), ('Bern, Bahnhof', 'Bern'));

      final train = t.legs[2] as RideLeg;
      expect(train.lineName, 'IC8');
      expect(train.mode, TransportMode.train);
      expect(train.to.effectiveQuay, '34');

      // Die Störung hängt an der zweiten Verbindung (IC1).
      expect(r.trips[1].situationRefs, {r.situations.single.id});
      expect(r.trips[2].transfers, 2);
    });

    test('ab Standort mit Ankunftszeit: Fussweg zuerst', () {
      final r = parseTripResponse(fixture('real_trip_geo_arrive.xml'));
      final t = r.trips.first;
      final walk = t.legs.first as WalkLeg;
      expect(walk.from.name, 'Mein Standort');
      expect(walk.duration, const Duration(minutes: 10));
      // Abfahrt = erste Fahrt minus Fussweg.
      expect(t.departure, DateTime.utc(2026, 12, 5, 17));
      expect(t.rides.first.mode, TransportMode.sbahn);
    });

    test('Französisch, Standseilbahn', () {
      final r = parseTripResponse(
        fixture('real_trip_lugano_biel_fr.xml'),
        language: 'fr',
      );
      expect(r.trips, hasLength(4));
      expect(
        r.trips.expand((t) => t.rides).map((l) => l.mode),
        contains(TransportMode.funicular),
      );
      expect(r.trips[2].rides.first.destination, 'Bâle CFF');
    });
  });

  group('Sonderfälle', () {
    String wrap(String inner) =>
        '<OJP xmlns="http://www.vdv.de/ojp" '
        'xmlns:siri="http://www.siri.org.uk/siri"><OJPResponse>'
        '<siri:ServiceDelivery><OJPTripDelivery>$inner</OJPTripDelivery>'
        '</siri:ServiceDelivery></OJPResponse></OJP>';

    String ride({
      String board =
          '<ServiceDeparture><TimetabledTime>'
          '2026-12-05T10:00:00Z</TimetabledTime></ServiceDeparture>',
      String extra = '',
      String journey = 'J1',
    }) =>
        '<Leg><TimedLeg><LegBoard><StopPointName><Text>A</Text>'
        '</StopPointName>$board$extra</LegBoard><LegAlight><StopPointName>'
        '<Text>B</Text></StopPointName><ServiceArrival><TimetabledTime>'
        '2026-12-05T10:10:00Z</TimetabledTime></ServiceArrival></LegAlight>'
        '<Service><JourneyRef>$journey</JourneyRef><PublicCode>7</PublicCode>'
        '<Mode><PtMode>tram</PtMode></Mode><Cancelled>true</Cancelled>'
        '</Service></TimedLeg></Leg>';

    test('keine Treffer, fehlende Delivery, Fehler', () {
      expect(
        parseTripResponse(
          wrap(
            [
              '<siri:ErrorCondition><siri:OtherError><siri:Description>',
              'TRIP_NOTRIPFOUND NO_RESULTS</siri:Description>',
              '</siri:OtherError></siri:ErrorCondition>',
            ].join(),
          ),
        ).trips,
        isEmpty,
      );
      expect(
        () => parseTripResponse(
          '<OJP xmlns="http://www.vdv.de/ojp"><OJPResponse/></OJP>',
        ),
        throwsA(isA<OjpParseException>()),
      );
    });

    test('Ausfall, PublicCode, Duplikate, kaputte Teilstücke', () {
      final r = parseTripResponse(
        wrap(
          '<TripResult><Trip><Id>a</Id>${ride()}</Trip></TripResult>'
          // gleiche Fahrt nochmals
          '<TripResult><Trip><Id>b</Id>${ride()}</Trip></TripResult>'
          // ohne Zeit
          '<TripResult><Trip><Id>c</Id>${ride(board: '', journey: 'J2')}'
          '</Trip></TripResult>'
          // unbekanntes Teilstück
          '<TripResult><Trip><Id>d</Id><Leg><Foo/></Leg></Trip></TripResult>'
          // leer und ohne Trip
          '<TripResult><Trip><Id>e</Id></Trip></TripResult><TripResult/>',
        ),
      );
      final t = r.trips.single;
      expect(t.id, 'a');
      final leg = t.rides.single;
      expect(leg.lineName, '7');
      expect(leg.cancelled, isTrue);
      expect(t.hasCancellation, isTrue);
      expect(t.transfers, 0);
    });

    test('nur Fussweg: Zeiten aus Start und Ende', () {
      final r = parseTripResponse(
        wrap(
          '<TripResult><Trip><Id>w</Id>'
          '<StartTime>2026-12-05T10:00:00Z</StartTime>'
          '<EndTime>2026-12-05T10:12:00Z</EndTime>'
          '<Leg><Duration>PT12M</Duration><ContinuousLeg><LegStart><Name>'
          '<Text>Hier</Text></Name></LegStart><LegEnd><siri:StopPointRef>'
          'x</siri:StopPointRef><Name><Text>Dort</Text></Name></LegEnd>'
          '</ContinuousLeg></Leg></Trip></TripResult>',
        ),
      );
      final t = r.trips.single;
      expect(t.transfers, 0);
      expect(t.departure, DateTime.utc(2026, 12, 5, 10));
      expect(t.arrival, DateTime.utc(2026, 12, 5, 10, 12));
      expect(t.legs.single.duration, const Duration(minutes: 12));
      expect(t.legs.single.to.stopRef, 'x');
    });

    test('zwei Fusswege ohne Zeiten', () {
      final r = parseTripResponse(
        wrap(
          '<TripResult><Trip><Id>w</Id>'
          '<StartTime>2026-12-05T10:00:00Z</StartTime>'
          '<Leg><TransferLeg><LegStart><Name><Text>A</Text></Name></LegStart>'
          '<LegEnd><Name><Text>B</Text></Name></LegEnd></TransferLeg></Leg>'
          '<Leg><TransferLeg><LegStart><Name><Text>B</Text></Name></LegStart>'
          '<LegEnd><Name><Text>C</Text></Name></LegEnd>'
          '<Duration>PT1M30S</Duration></TransferLeg></Leg>'
          '</Trip></TripResult>',
        ),
      );
      final t = r.trips.single;
      expect(t.departure, DateTime.utc(2026, 12, 5, 10));
      // Ohne EndTime bleibt nur die Startzeit.
      expect(t.arrival, DateTime.utc(2026, 12, 5, 10));
      expect(t.legs.last.duration, const Duration(seconds: 90));
      expect(t.legs.first.duration, Duration.zero);
    });

    test('Trip ganz ohne Zeiten', () {
      const t = Trip(
        id: 'x',
        legs: [
          WalkLeg(
            from: TripStop(name: 'A'),
            to: TripStop(name: 'B'),
            duration: Duration.zero,
          ),
        ],
      );
      expect(t.departure, DateTime.fromMillisecondsSinceEpoch(0, isUtc: true));
      const ride = RideLeg(
        from: TripStop(name: 'A'),
        to: TripStop(name: 'B', plannedQuay: '1', estimatedQuay: '2'),
        lineName: '1',
        mode: TransportMode.bus,
        destination: 'B',
      );
      expect(ride.duration, Duration.zero);
      expect(ride.to.isQuayChange, isTrue);
      expect(ride.from.delay, isNull);
    });

    test('Dauern', () {
      expect(
        parseOjpDuration('PT1H19M'),
        const Duration(hours: 1, minutes: 19),
      );
      expect(parseOjpDuration('P1DT2S'), const Duration(days: 1, seconds: 2));
      expect(parseOjpDuration('PT0.5S'), const Duration(milliseconds: 500));
      expect(parseOjpDuration('PT'), isNull);
      expect(parseOjpDuration('P'), isNull);
      expect(parseOjpDuration('1h'), isNull);
      expect(parseOjpDuration(null), isNull);
    });
  });
}
