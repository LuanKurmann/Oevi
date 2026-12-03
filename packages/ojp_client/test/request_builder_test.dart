import 'package:ojp_client/ojp_client.dart';
import 'package:ojp_client/src/xml/xml_helpers.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

void main() {
  final now = DateTime.utc(2026, 12, 3, 6, 10, 5, 123);
  final builder = OjpRequestBuilder(
    requestorRef: 'Oevi-Test',
    clock: () => now,
  );

  XmlElement request(String xml, String name) {
    final doc = XmlDocument.parse(xml);
    final root = doc.rootElement;
    expect(root.localName, 'OJP');
    expect(root.namespaceUri, ojpNamespace);
    expect(root.getAttribute('version'), '2.0');
    final service = root.descendantsNamed('ServiceRequest').single;
    expect(service.namespaceUri, siriNamespace);
    expect(service.childText('RequestorRef'), 'Oevi-Test');
    expect(service.childText('RequestTimestamp'), '2026-12-03T06:10:05Z');
    return service.child(name)!;
  }

  group('locationsByName', () {
    test('baut eine gültige LocationInformationRequest', () {
      final req = request(
        builder.locationsByName('  Bern  ', maxResults: 5),
        'OJPLocationInformationRequest',
      );
      expect(req.child('InitialInput')!.childText('Name'), 'Bern');
      final restrictions = req.child('Restrictions')!;
      expect(restrictions.childText('Type'), 'stop');
      expect(restrictions.childText('NumberOfResults'), '5');
    });

    test('escaped Sonderzeichen sicher', () {
      final xml = builder.locationsByName('Zürich <HB> & "Co"');
      expect(xml, contains('Zürich &lt;HB'));
      expect(xml, contains('&amp;'));
      expect(xml, isNot(contains('<HB>')));
      final req = request(xml, 'OJPLocationInformationRequest');
      expect(
        req.child('InitialInput')!.childText('Name'),
        'Zürich <HB> & "Co"',
      );
    });

    test('lehnt leere Suche und ungültige Trefferzahl ab', () {
      expect(() => builder.locationsByName('   '), throwsArgumentError);
      expect(
        () => builder.locationsByName('Bern', maxResults: 0),
        throwsRangeError,
      );
      expect(
        () => builder.locationsByName(
          'Bern',
          maxResults: OjpRequestBuilder.maxResultsLimit + 1,
        ),
        throwsRangeError,
      );
    });
  });

  group('locationsNear', () {
    test('enthält Kreis mit Zentrum und Radius', () {
      final req = request(
        builder.locationsNear(
          GeoPosition(latitude: 46.949, longitude: 7.439),
          radiusMeters: 300,
          maxResults: 3,
        ),
        'OJPLocationInformationRequest',
      );
      final circle = req.descendantsNamed('Circle').single;
      final center = circle.child('Center')!;
      expect(center.child('Longitude')!.namespaceUri, siriNamespace);
      expect(center.childText('Longitude'), '7.439000');
      expect(center.childText('Latitude'), '46.949000');
      expect(circle.childText('Radius'), '300');
      expect(req.child('Restrictions')!.childText('NumberOfResults'), '3');
    });

    test('lehnt ungültigen Radius ab', () {
      final p = GeoPosition(latitude: 46, longitude: 7);
      expect(() => builder.locationsNear(p, radiusMeters: 0), throwsRangeError);
      expect(
        () => builder.locationsNear(
          p,
          radiusMeters: OjpRequestBuilder.maxRadiusMeters + 1,
        ),
        throwsRangeError,
      );
    });
  });

  group('departures', () {
    test('Standard: jetzt, Echtzeit, nur Abfahrten', () {
      final req = request(builder.departures('8507000'), 'OJPStopEventRequest');
      final location = req.child('Location')!;
      expect(location.child('PlaceRef')!.childText('StopPointRef'), '8507000');
      expect(location.childText('DepArrTime'), '2026-12-03T06:10:05Z');
      final params = req.child('Params')!;
      expect(params.childText('NumberOfResults'), '20');
      expect(params.childText('StopEventType'), 'departure');
      expect(params.childText('IncludePreviousCalls'), 'false');
      expect(params.childText('IncludeOnwardCalls'), 'false');
      expect(params.childText('UseRealtimeData'), 'full');
    });

    test('mit Startzeit in Ortszeit wird nach UTC umgerechnet', () {
      final local = DateTime.parse('2026-12-03T08:00:00+01:00');
      final req = request(
        builder.departures(
          ' 8507000 ',
          from: local,
          maxResults: 5,
          realtime: false,
        ),
        'OJPStopEventRequest',
      );
      expect(
        req.child('Location')!.childText('DepArrTime'),
        '2026-12-03T07:00:00Z',
      );
      expect(req.child('Params')!.childText('UseRealtimeData'), 'none');
      expect(req.child('Params')!.childText('NumberOfResults'), '5');
    });

    test('lehnt leere Haltestelle ab', () {
      expect(() => builder.departures(' '), throwsArgumentError);
      expect(() => builder.departures('1', maxResults: 101), throwsRangeError);
    });
  });

  test('Standard-RequestorRef enthält keine personenbezogenen Daten', () {
    final xml = OjpRequestBuilder(clock: () => now).locationsByName('Bern');
    expect(xml, contains('<siri:RequestorRef>Oevi</siri:RequestorRef>'));
  });

  test('Standarduhr wird verwendet, wenn keine angegeben ist', () {
    final before = DateTime.now().toUtc().subtract(const Duration(seconds: 1));
    final xml = OjpRequestBuilder().departures('1');
    final ts = XmlDocument.parse(xml).rootElement
        .descendantsNamed('DepArrTime')
        .single
        .innerText;
    expect(DateTime.parse(ts).isAfter(before), isTrue);
  });

  test('formatOjpTimestamp entfernt Millisekunden und nutzt UTC', () {
    expect(
      formatOjpTimestamp(DateTime.utc(2026, 1, 2, 3, 4, 5, 999)),
      '2026-01-02T03:04:05Z',
    );
    expect(
      formatOjpTimestamp(DateTime.utc(2026, 1, 2, 3, 4, 5)),
      '2026-01-02T03:04:05Z',
    );
  });

  test('Sprache für Texte und Störungsmeldungen', () {
    final b = OjpRequestBuilder(clock: () => DateTime.utc(2026, 12, 3));
    final fr = b.departures('8507000', language: 'fr');
    expect(
      fr,
      contains(
        '<siri:ServiceRequestContext>\n'
        '        <siri:Language>fr</siri:Language>',
      ),
    );
    // Der Kontext steht vor dem Zeitstempel (Schema-Reihenfolge).
    expect(
      fr.indexOf('ServiceRequestContext'),
      lessThan(fr.indexOf('RequestTimestamp')),
    );
    expect(b.departures('8507000'), isNot(contains('ServiceRequestContext')));
    expect(
      b.locationsByName('Bern', language: ' '),
      isNot(contains('Language')),
    );
    expect(b.locationsByName('Bern', language: 'it'), contains('>it<'));
  });
}
