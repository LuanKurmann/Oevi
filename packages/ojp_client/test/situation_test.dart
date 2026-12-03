import 'package:ojp_client/ojp_client.dart';
import 'package:test/test.dart';

import 'helpers/fixtures.dart';

/// Störungsmeldungen aus echten Antworten (3. Dezember 2026, ca. 15 Uhr).
void main() {
  final now = DateTime.utc(2026, 12, 3, 14);

  StopEvents events(String name, String language) =>
      parseStopEvents(fixture(name), language: language);

  Situation byText(List<Situation> list, String start) =>
      list.firstWhere((s) => s.summary?.startsWith(start) ?? false);

  group('Biel/Bienne (französisch)', () {
    final e = events('real_ser_biel_situations_fr.xml', 'fr');

    test('alle Meldungen, Texte auf Französisch', () {
      expect(e.situations, hasLength(4));
      final bern = byText(e.situations, 'Le trafic ferroviaire est restreint');
      expect(bern.reason, 'Des travaux en sont la cause.');
      expect(bern.consequence, contains('suppressions de trains'));
      expect(bern.recommendation, contains('transport de remplacement'));
      expect(bern.duration, contains('05.12.2026'));
      expect(bern.description, contains('RE1'));
      expect(bern.affectedLines, ['RE1', 'RE7', 'S1', 'S2', 'S3', 'S31']);
      expect(bern.affectedStops, hasLength(3));
      expect(bern.cause, 'constructionWork');
      expect(bern.severity, 'normal');
      expect(bern.priority, 3);
      expect(bern.planned, isTrue);
      expect(bern.version, 1);
    });

    test('geplante Bauarbeiten: relevant, aber noch nicht aktiv', () {
      final bern = byText(e.situations, 'Le trafic ferroviaire est restreint');
      expect(bern.isRelevantAt(now), isTrue);
      expect(bern.isActiveAt(now), isFalse);
      expect(bern.nextStartAfter(now), DateTime.utc(2026, 12, 5, 0, 5));
      expect(bern.endAfter(now), DateTime.utc(2026, 12, 7, 4));
    });

    test('Meldung ohne Text und abgelaufen → nicht relevant', () {
      final silent = e.situations.singleWhere((s) => !s.hasText);
      expect(silent.version, 8);
      expect(silent.isRelevantAt(now), isFalse);
      expect(silent.nextStartAfter(now), isNull);
      expect(silent.endAfter(now), isNull);
      // Trotzdem verweisen Abfahrten darauf.
      expect(
        e.departures.where((d) => d.situationRefs.contains(silent.id)),
        isNotEmpty,
      );
    });
  });

  test('Lugano (italienisch): Ersatzhaltestelle und Veranstaltung', () {
    final e = events('real_ser_lugano_situations_it.xml', 'it');
    final stop = byText(e.situations, 'La fermata Lugano, Centro');
    expect(stop.reason, 'Motivo è una manifestazione.');
    expect(stop.consequence, contains('ALLA CORSIA C'));
    expect(stop.affectedStops, ['Lugano, Centro']);
    expect(stop.affectedLines, isEmpty);
    expect(stop.cause, 'undefinedAlertCause');
    expect(stop.isActiveAt(now), isTrue);
    expect(stop.nextStartAfter(now), isNull);
    final lines = byText(e.situations, 'Circolazione degli autobus');
    expect(lines.affectedLines, ['19', '441', '461', '462']);
    final bus461 = e.departures.firstWhere((d) => d.lineName == '461');
    expect(bus461.situationRefs.toSet(), {stop.id, lines.id});
  });

  test('Bern (deutsch) und alte Antwort mit xml:lang="DE"', () {
    final bern = events('real_ser_bern_situations_de.xml', 'de');
    expect(bern.situations.where((s) => s.hasText), hasLength(2));
    final old = events('real_ser_lugano_centro.xml', 'de');
    expect(
      old.situations.single.summary,
      'Unregelmässiger Busverkehr der Linien 19, 441, 461 und 462.',
    );
  });

  test('fehlt die Sprache, gilt die erste vorhandene', () {
    final e = events('real_ser_lugano_situations_it.xml', 'rm');
    expect(e.situations.first.summary, startsWith('La fermata'));
  });

  test('Versionen werden zusammengeführt, Texte verbunden', () {
    String situation(int version, String text) =>
        '''
      <PtSituation>
        <siri:SituationNumber>s1</siri:SituationNumber>
        <siri:Version>$version</siri:Version>
        <siri:ValidityPeriod><siri:StartTime>2026-12-03T10:00:00Z</siri:StartTime></siri:ValidityPeriod>
        <siri:PublishingActions><siri:PublishingAction><siri:PassengerInformationAction>
          <siri:Perspective>stopPoint</siri:Perspective>
          <siri:TextualContent>
            <siri:SummaryContent><siri:SummaryText xml:lang="DE">$text</siri:SummaryText></siri:SummaryContent>
            <siri:DescriptionContent><siri:DescriptionText xml:lang="DE">A</siri:DescriptionText></siri:DescriptionContent>
            <siri:DescriptionContent><siri:DescriptionText xml:lang="DE">B</siri:DescriptionText></siri:DescriptionContent>
            <siri:DescriptionContent><siri:DescriptionText xml:lang="DE">A</siri:DescriptionText></siri:DescriptionContent>
          </siri:TextualContent>
        </siri:PassengerInformationAction></siri:PublishingAction></siri:PublishingActions>
      </PtSituation>''';
    final body =
        '''
<OJP xmlns="http://www.vdv.de/ojp" xmlns:siri="http://www.siri.org.uk/siri" version="2.0">
  <OJPResponse><siri:ServiceDelivery><OJPStopEventDelivery>
    <StopEventResponseContext><Situations>
      ${situation(2, 'neu')}
      ${situation(1, 'alt')}
      <PtSituation><siri:Version>1</siri:Version></PtSituation>
    </Situations></StopEventResponseContext>
  </OJPStopEventDelivery></siri:ServiceDelivery></OJPResponse>
</OJP>''';
    final s = parseStopEvents(body).situations.single;
    expect(s.summary, 'neu');
    expect(s.description, 'A\nB');
    expect(s.planned, isFalse);
    expect(s.publication, isNull);
    expect(s.isActiveAt(DateTime.utc(2026, 12, 3, 11)), isTrue);
    expect(s.isRelevantAt(DateTime.utc(2026, 12, 3, 9)), isTrue);
    expect(s.endAfter(DateTime.utc(2026, 12, 3, 11)), isNull);
    expect(s, const Situation(id: 's1', version: 2));
    expect(s.hashCode, const Situation(id: 's1', version: 2).hashCode);
    expect(s.toString(), 'Situation(s1 v2, neu)');
  });

  test('ohne Zeitraum: immer aktiv; ohne Treffer leer', () {
    const s = Situation(id: 'x', summary: 'Hallo');
    expect(s.isActiveAt(DateTime.utc(2000)), isTrue);
    expect(s.isRelevantAt(DateTime.utc(2000)), isTrue);
    expect(parseStopEvents(fixture('ser_no_events.xml')).situations, isEmpty);
  });

  test('SituationPeriod', () {
    final p = SituationPeriod(DateTime.utc(2026), DateTime.utc(2027));
    expect(p.contains(DateTime.utc(2026, 6)), isTrue);
    expect(p.contains(DateTime.utc(2027)), isFalse);
    expect(p.contains(DateTime.utc(2025)), isFalse);
    expect(
      SituationPeriod(DateTime.utc(2026)).contains(DateTime.utc(2030)),
      isTrue,
    );
    expect(p, SituationPeriod(DateTime.utc(2026), DateTime.utc(2027)));
    expect(p.hashCode, isNot(SituationPeriod(DateTime.utc(2026)).hashCode));
    expect(p.toString(), startsWith('SituationPeriod(2026'));
  });
}
