import 'package:oevi/features/disruptions/domain/disruption.dart';

/// Erfundene Störungsmeldungen für den Demo-Fahrplan, in vier Sprachen und
/// relativ zum heutigen Tag – so lassen sich Störungen ohne API-Key
/// vorführen.
List<Disruption> demoDisruptions(String stopId, DateTime now, String language) {
  final local = now.toLocal();
  final today = DateTime(local.year, local.month, local.day);
  final saturday = today.add(
    Duration(days: (DateTime.saturday - today.weekday) % 7),
  );
  String t(Map<String, String> texts) => texts[language] ?? texts['de']!;

  return switch (stopId) {
    'demo:bern-zytglogge' => [
      Disruption(
        id: 'demo:fest',
        title: t(const {
          'de': 'Tram 6 und 7 fahren wegen eines Umzugs unregelmässig.',
          'fr': 'Les trams 6 et 7 circulent de manière irrégulière en raison d’un cortège.',
          'it':
              'I tram 6 e 7 circolano in modo irregolare a causa di un corteo.',
          'en': 'Trams 6 and 7 run irregularly because of a parade.',
        }),
        cause: DisruptionCause.event,
        planned: true,
        validity: [
          (
            start: today.add(const Duration(hours: 6)).toUtc(),
            end: today.add(const Duration(hours: 22)).toUtc(),
          ),
        ],
        reason: t(const {
          'de': 'Grund ist eine Veranstaltung in der Altstadt.',
          'fr': 'La cause est une manifestation dans la vieille ville.',
          'it': 'Il motivo è una manifestazione nel centro storico.',
          'en': 'The reason is an event in the old town.',
        }),
        consequence: t(const {
          'de': 'Mit Verspätungen und Umleitungen ist zu rechnen.',
          'fr': 'Des retards et des déviations sont à prévoir.',
          'it': 'Sono da prevedere ritardi e deviazioni.',
          'en': 'Expect delays and diversions.',
        }),
        recommendation: t(const {
          'de': 'Plane etwas mehr Zeit ein. Övi drückt dir die Daumen.',
          'fr': 'Prévois un peu plus de temps. Övi croise les doigts pour toi.',
          'it': 'Calcola un po’ di tempo in più. Övi incrocia le dita per te.',
          'en': 'Allow a little extra time. Övi keeps its fingers crossed.',
        }),
        lines: const ['6', '7'],
        stops: const ['Bern, Zytglogge'],
      ),
    ],
    '8503000' => [
      Disruption(
        id: 'demo:bau',
        title: t(const {
          'de': 'Bauarbeiten zwischen Zürich HB und Zürich Oerlikon.',
          'fr': 'Travaux entre Zürich HB et Zürich Oerlikon.',
          'it': 'Lavori tra Zürich HB e Zürich Oerlikon.',
          'en': 'Engineering work between Zürich HB and Zürich Oerlikon.',
        }),
        cause: DisruptionCause.construction,
        planned: true,
        validity: [
          (
            start: saturday.add(const Duration(minutes: 30)).toUtc(),
            end: saturday.add(const Duration(days: 2, hours: 4)).toUtc(),
          ),
        ],
        reason: t(const {
          'de': 'Grund sind Bauarbeiten.',
          'fr': 'La cause sont des travaux.',
          'it': 'Il motivo sono dei lavori.',
          'en': 'The reason is engineering work.',
        }),
        consequence: t(const {
          'de': 'Die S3 fällt zwischen Zürich HB und Zürich Oerlikon aus.',
          'fr': 'Le S3 est supprimé entre Zürich HB et Zürich Oerlikon.',
          'it': 'La S3 è soppressa tra Zürich HB e Zürich Oerlikon.',
          'en': 'The S3 does not run between Zürich HB and Zürich Oerlikon.',
        }),
        recommendation: t(const {
          'de': 'Benütze die Ersatzbusse ab Bahnhofquai.',
          'fr': 'Utilise les bus de remplacement depuis le Bahnhofquai.',
          'it': 'Usa i bus sostitutivi dal Bahnhofquai.',
          'en': 'Use the replacement buses from Bahnhofquai.',
        }),
        lines: const ['S3'],
        stops: const ['Zürich HB', 'Zürich Oerlikon'],
      ),
    ],
    'demo:luzern-bahnhofquai' => [
      Disruption(
        id: 'demo:sturm',
        title: t(const {
          'de': 'Sturmwarnung: Einzelne Kursschiffe fallen aus.',
          'fr': 'Avis de tempête : certains bateaux sont supprimés.',
          'it': 'Allerta tempesta: alcuni battelli sono soppressi.',
          'en': 'Storm warning: some boat services are cancelled.',
        }),
        cause: DisruptionCause.weather,
        severe: true,
        validity: [
          (
            start: today.toUtc(),
            end: today.add(const Duration(days: 1)).toUtc(),
          ),
        ],
        reason: t(const {
          'de': 'Grund ist ein Unwetter über dem Vierwaldstättersee.',
          'fr': 'La cause est un orage sur le lac des Quatre-Cantons.',
          'it': 'Il motivo è un temporale sul Lago dei Quattro Cantoni.',
          'en': 'The reason is a storm over Lake Lucerne.',
        }),
        consequence: t(const {
          'de': 'Einzelne Kurse fallen aus.',
          'fr': 'Certaines courses sont supprimées.',
          'it': 'Alcune corse sono soppresse.',
          'en': 'Some services are cancelled.',
        }),
        lines: const ['Schiff'],
        stops: const ['Luzern, Bahnhofquai'],
      ),
    ],
    _ => const [],
  };
}
