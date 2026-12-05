// Datenschutzerklärung und Impressum der Övi-App (ausgeliefert unter
// /datenschutz und /impressum). Hinweis: kein Ersatz für eine juristische
// Prüfung (siehe docs/KONZEPT.md §6).

/// Stand der Texte.
const legalUpdated = {
  'de': '5. Dezember 2026',
  'fr': '5 décembre 2026',
  'it': '5 dicembre 2026',
  'en': '5 December 2026',
};

const ({String name, Map<String, String> country, String email}) _contact = (
  name: 'Luan Kurmann',
  country: {
    'de': 'Schweiz',
    'fr': 'Suisse',
    'it': 'Svizzera',
    'en': 'Switzerland',
  },
  email: 'luan@kurmann.dev',
);

/// Unterstützte Sprachen, erste ist Standard.
const legalLanguages = ['de', 'fr', 'it', 'en'];

typedef LegalPage = ({String title, List<(String, List<String>)> sections});

LegalPage privacyPage(String lang) => switch (lang) {
  'fr' => (
    title: 'Protection des données',
    sections: [
      (
        'Responsable',
        ['${_contact.name}, ${_contact.country['fr']}, ${_contact.email}'],
      ),
      (
        'En bref',
        [
          'Övi n’a pas besoin de compte, ne contient ni publicité ni pistage et ne collecte aucune donnée d’utilisation. Tes favoris, trajets réguliers, historique de recherche, réglages et départs mis en cache restent uniquement sur ton appareil.',
        ],
      ),
      (
        'Serveur Övi',
        [
          'Les requêtes d’horaire et de météo passent par le serveur Övi, hébergé chez Infomaniak en Suisse. Il transmet les requêtes à opentransportdata.swiss et à Open-Meteo et conserve brièvement les réponses en mémoire pour que les requêtes identiques ne soient envoyées qu’une fois.',
          'Le serveur voit ton adresse IP. Il ne l’utilise que pour limiter le nombre de requêtes par appareil, la garde au plus une minute en mémoire et ne l’enregistre jamais. Il n’y a pas de journal d’accès. Les compteurs (p. ex. nombre de requêtes) ne contiennent aucune donnée personnelle.',
        ],
      ),
      (
        'Horaire',
        [
          'Pour les départs, la recherche d’arrêts et les itinéraires, les termes recherchés, identifiants d’arrêts ainsi que départ et destination sont transmis à opentransportdata.swiss (Plateforme open data de la mobilité suisse). Ce service ne voit que le serveur Övi, pas ton appareil.',
        ],
      ),
      (
        'Position',
        [
          'Övi n’utilise ta position que si tu ouvres « À proximité » ou choisis « Ma position » pour un itinéraire et l’autorises, et seulement tant que l’app est ouverte. Elle est arrondie à environ 100 m avant l’envoi et n’est jamais enregistrée.',
        ],
      ),
      (
        'Météo',
        [
          'Pour la météo du monde d’Övi, Övi demande à Open-Meteo, au plus une fois par heure, la météo à ton premier arrêt favori, arrondie à environ 1 km. Tu peux le désactiver sous Apparence.',
        ],
      ),
      (
        'Notifications et arrière-plan',
        [
          'Pour tes trajets réguliers, Övi consulte en arrière-plan les départs de l’arrêt concerné, seulement de 30 minutes avant jusqu’à la fin de la plage horaire, environ toutes les 5 minutes. Les notifications sont créées sur l’appareil, sans service push.',
        ],
      ),
      (
        'Tes droits',
        [
          'Övi ne conserve aucune donnée personnelle sur toi en dehors de ton appareil. Tu peux tout supprimer en désinstallant l’app. Pour toute question ou pour exercer tes droits selon la LPD suisse (et le RGPD), écris à ${_contact.email}.',
        ],
      ),
    ],
  ),
  'it' => (
    title: 'Protezione dei dati',
    sections: [
      (
        'Responsabile',
        ['${_contact.name}, ${_contact.country['it']}, ${_contact.email}'],
      ),
      (
        'In breve',
        [
          'Övi non richiede un account, non contiene pubblicità né tracciamento e non raccoglie dati d’uso. Preferiti, tragitti abituali, cronologia delle ricerche, impostazioni e partenze memorizzate restano solo sul tuo dispositivo.',
        ],
      ),
      (
        'Server Övi',
        [
          'Le richieste di orario e meteo passano dal server Övi, ospitato presso Infomaniak in Svizzera. Inoltra le richieste a opentransportdata.swiss e Open-Meteo e tiene brevemente in memoria le risposte, così richieste uguali vengono inviate una sola volta.',
          'Il server vede il tuo indirizzo IP. Lo usa solo per limitare il numero di richieste per dispositivo, lo tiene in memoria al massimo un minuto e non lo salva mai. Non c’è un registro degli accessi. I contatori (p. es. numero di richieste) non contengono dati personali.',
        ],
      ),
      (
        'Orario',
        [
          'Per partenze, ricerca di fermate e collegamenti, i termini di ricerca, gli identificativi delle fermate e partenza e destinazione vengono trasmessi a opentransportdata.swiss (piattaforma open data per la mobilità in Svizzera). Il servizio vede solo il server Övi, non il tuo dispositivo.',
        ],
      ),
      (
        'Posizione',
        [
          'Övi usa la tua posizione solo se apri «Nelle vicinanze» o scegli «La mia posizione» per un collegamento e lo consenti, e solo finché l’app è aperta. Prima dell’invio viene arrotondata a circa 100 m e non viene mai salvata.',
        ],
      ),
      (
        'Meteo',
        [
          'Per il meteo del mondo di Övi, Övi chiede a Open-Meteo al massimo una volta all’ora il tempo alla tua prima fermata preferita, arrotondata a circa 1 km. Puoi disattivarlo in Aspetto.',
        ],
      ),
      (
        'Notifiche e background',
        [
          'Per i tuoi tragitti abituali Övi consulta in background le partenze della fermata solo da 30 minuti prima fino alla fine della fascia oraria, circa ogni 5 minuti. Le notifiche vengono create sul dispositivo, senza servizio push.',
        ],
      ),
      (
        'I tuoi diritti',
        [
          'Övi non conserva dati personali su di te al di fuori del tuo dispositivo. Puoi cancellare tutto disinstallando l’app. Per domande o per esercitare i tuoi diritti secondo la LPD svizzera (e il GDPR) scrivi a ${_contact.email}.',
        ],
      ),
    ],
  ),
  'en' => (
    title: 'Privacy policy',
    sections: [
      (
        'Controller',
        ['${_contact.name}, ${_contact.country['en']}, ${_contact.email}'],
      ),
      (
        'In short',
        [
          'Övi needs no account, has no ads or tracking and collects no usage data. Your favourites, commute routines, search history, settings and cached departures stay on your device only.',
        ],
      ),
      (
        'Övi server',
        [
          'Timetable and weather requests go through the Övi server, hosted by Infomaniak in Switzerland. It forwards the requests to opentransportdata.swiss and Open-Meteo and briefly keeps the answers in memory so that identical requests are only sent once.',
          'The server sees your IP address. It only uses it to limit the number of requests per device, keeps it in memory for at most one minute and never stores it. There is no access log. Counters (e.g. number of requests) contain no personal data.',
        ],
      ),
      (
        'Timetable',
        [
          'For departures, stop search and journeys, search terms, stop identifiers and the start and destination are sent to opentransportdata.swiss (Open Data Platform Mobility Switzerland). That service only sees the Övi server, not your device.',
        ],
      ),
      (
        'Location',
        [
          'Övi only uses your location when you open “Nearby” or choose “My location” for a journey and allow it, and only while the app is open. It is rounded to about 100 m before sending and never stored.',
        ],
      ),
      (
        'Weather',
        [
          'For the weather in Övi’s world, Övi asks Open-Meteo at most once an hour for the weather at your first favourite stop, rounded to about 1 km. You can turn this off under Appearance.',
        ],
      ),
      (
        'Notifications and background',
        [
          'For your commute routines, Övi checks that stop’s departures in the background only from 30 minutes before until the end of the time window, about every 5 minutes. Notifications are created on the device; there is no push service.',
        ],
      ),
      (
        'Your rights',
        [
          'Övi keeps no personal data about you outside your device. You can delete everything by uninstalling the app. For questions or to exercise your rights under the Swiss FADP (and the GDPR), write to ${_contact.email}.',
        ],
      ),
    ],
  ),
  _ => (
    title: 'Datenschutzerklärung',
    sections: [
      (
        'Verantwortlich',
        ['${_contact.name}, ${_contact.country['de']}, ${_contact.email}'],
      ),
      (
        'Kurz gesagt',
        [
          'Övi braucht kein Konto, enthält weder Werbung noch Tracking und sammelt keine Nutzungsdaten. Deine Favoriten, Pendel-Routinen, dein Suchverlauf, deine Einstellungen und zwischengespeicherte Abfahrten bleiben nur auf deinem Gerät.',
        ],
      ),
      (
        'Övi-Server',
        [
          'Fahrplan- und Wetterabfragen laufen über den Övi-Server bei Infomaniak in der Schweiz. Er leitet die Anfragen an opentransportdata.swiss und Open-Meteo weiter und hält die Antworten kurz im Speicher, damit gleiche Anfragen nur einmal hinausgehen.',
          'Der Server sieht deine IP-Adresse. Er nutzt sie nur, um die Zahl der Anfragen je Gerät zu begrenzen, hält sie höchstens eine Minute im Speicher und speichert sie nie. Es gibt kein Zugriffsprotokoll. Zähler (z. B. Anzahl Anfragen) enthalten keine Personendaten.',
        ],
      ),
      (
        'Fahrplan',
        [
          'Für Abfahrten, Haltestellensuche und Verbindungen werden Suchbegriffe, Haltestellen-Kennungen sowie Start und Ziel an opentransportdata.swiss (Open-Data-Plattform Mobilität Schweiz) übermittelt. Dieser Dienst sieht nur den Övi-Server, nicht dein Gerät.',
        ],
      ),
      (
        'Standort',
        [
          'Den Standort nutzt Övi nur, wenn du «In der Nähe» öffnest oder bei einer Verbindung «Mein Standort» wählst und es erlaubst, und nur, solange die App offen ist. Er wird vor dem Senden auf rund 100 m gerundet und nie gespeichert.',
        ],
      ),
      (
        'Wetter',
        [
          'Für das Wetter der Övi-Welt fragt Övi höchstens stündlich Open-Meteo nach dem Wetter bei deiner ersten Lieblingshaltestelle, auf rund 1 km gerundet. Das lässt sich unter Darstellung ausschalten.',
        ],
      ),
      (
        'Benachrichtigungen und Hintergrund',
        [
          'Für deine Pendel-Routinen fragt Övi im Hintergrund die Abfahrten der Haltestelle ab, nur ab 30 Minuten vor bis zum Ende des Zeitfensters, etwa alle 5 Minuten. Benachrichtigungen entstehen auf dem Gerät, es gibt keinen Push-Dienst.',
        ],
      ),
      (
        'Deine Rechte',
        [
          'Övi speichert ausserhalb deines Geräts keine Personendaten über dich. Mit dem Deinstallieren der App ist alles gelöscht. Für Fragen oder deine Rechte nach dem Schweizer DSG (und der DSGVO) schreib an ${_contact.email}.',
        ],
      ),
    ],
  ),
};

LegalPage imprintPage(String lang) => switch (lang) {
  'fr' => (
    title: 'Mentions légales',
    sections: [
      ('Éditeur', [_contact.name, '${_contact.country['fr']}', _contact.email]),
      (
        'Remarque',
        [
          'Övi est une app privée et n’est pas une application officielle d’une entreprise de transport. Les données d’horaire proviennent de opentransportdata.swiss, la météo de Open-Meteo (CC BY 4.0). Aucune garantie quant à l’exactitude des données : en cas de doute, fie-toi aux affichages sur place.',
        ],
      ),
      ('Licence', ['Övi est un logiciel libre sous licence GNU GPL v3.']),
    ],
  ),
  'it' => (
    title: 'Note legali',
    sections: [
      ('Editore', [_contact.name, '${_contact.country['it']}', _contact.email]),
      (
        'Nota',
        [
          'Övi è un’app privata e non un’applicazione ufficiale di un’impresa di trasporto. I dati d’orario provengono da opentransportdata.swiss, il meteo da Open-Meteo (CC BY 4.0). Nessuna garanzia sulla correttezza dei dati: in caso di dubbio valgono le indicazioni sul posto.',
        ],
      ),
      ('Licenza', ['Övi è software libero con licenza GNU GPL v3.']),
    ],
  ),
  'en' => (
    title: 'Legal notice',
    sections: [
      (
        'Publisher',
        [_contact.name, '${_contact.country['en']}', _contact.email],
      ),
      (
        'Note',
        [
          'Övi is a private app and not an official app of any transport company. Timetable data comes from opentransportdata.swiss, weather from Open-Meteo (CC BY 4.0). No guarantee that the data is correct: when in doubt, the displays at the stop apply.',
        ],
      ),
      ('Licence', ['Övi is free software under the GNU GPL v3.']),
    ],
  ),
  _ => (
    title: 'Impressum',
    sections: [
      (
        'Herausgeber',
        [_contact.name, '${_contact.country['de']}', _contact.email],
      ),
      (
        'Hinweis',
        [
          'Övi ist eine private App und keine offizielle App eines Transportunternehmens. Fahrplandaten stammen von opentransportdata.swiss, Wetterdaten von Open-Meteo (CC BY 4.0). Keine Gewähr für die Richtigkeit der Daten: Im Zweifel gelten die Anzeigen vor Ort.',
        ],
      ),
      ('Lizenz', ['Övi ist freie Software unter der GNU GPL v3.']),
    ],
  ),
};

/// Sprache aus `?lang=` oder dem `Accept-Language`-Header, sonst Deutsch.
String pickLanguage(String? query, String? acceptLanguage) {
  if (query != null && legalLanguages.contains(query)) return query;
  for (final part in (acceptLanguage ?? '').split(',')) {
    final code = part.split(';').first.trim().toLowerCase().split('-').first;
    if (legalLanguages.contains(code)) return code;
  }
  return legalLanguages.first;
}

String _escape(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

/// Schlichte, barrierearme HTML-Seite (hell/dunkel, ohne externe Dateien).
String renderLegal(String path, String lang) {
  final page = path == 'impressum' ? imprintPage(lang) : privacyPage(lang);
  final other = path == 'impressum' ? privacyPage(lang) : imprintPage(lang);
  final otherPath = path == 'impressum' ? 'datenschutz' : 'impressum';
  final b = StringBuffer()
    ..write('<!doctype html><html lang="$lang"><head><meta charset="utf-8">')
    ..write(
      '<meta name="viewport" content="width=device-width, initial-scale=1">',
    )
    ..write('<title>Övi – ${_escape(page.title)}</title><style>')
    ..writeAll([
      ':root{color-scheme:light dark;--bg:#FBF8F3;--ink:#1F2A33;--muted:#5B6573;--accent:#0E7C86}',
      '@media (prefers-color-scheme:dark){:root{--bg:#1C2127;--ink:#EEF1F5;--muted:#A9B2BF;--accent:#6FD3DB}}',
      'body{margin:0;background:var(--bg);color:var(--ink);font:17px/1.55 system-ui,-apple-system,"Segoe UI",sans-serif}',
      'main{max-width:42rem;margin:0 auto;padding:1.5rem 1rem 3rem}',
      'h1{font-size:1.8rem;margin:.5rem 0 1rem}h2{font-size:1.15rem;margin:1.6rem 0 .3rem}',
      'p{margin:.3rem 0}nav{display:flex;flex-wrap:wrap;gap:.75rem;font-size:.95rem}',
      'a{color:var(--accent)}footer{margin-top:2rem;color:var(--muted);font-size:.9rem}',
    ])
    ..write('</style></head><body><main>')
    ..write('<nav aria-label="Sprache / Langue / Lingua / Language">');
  for (final l in legalLanguages) {
    b.write(
      l == lang
          ? '<strong aria-current="page">${l.toUpperCase()}</strong>'
          : '<a href="/$path?lang=$l" hreflang="$l">${l.toUpperCase()}</a>',
    );
  }
  b
    ..write('</nav><h1>${_escape(page.title)}</h1>')
    ..writeAll([
      for (final (heading, paragraphs) in page.sections)
        '<h2>${_escape(heading)}</h2>${paragraphs.map((p) => '<p>${_escape(p)}</p>').join()}',
    ])
    ..write('<footer><p>${_escape(legalUpdated[lang]!)}</p>')
    ..write(
      '<p><a href="/$otherPath?lang=$lang">${_escape(other.title)}</a></p>',
    )
    ..write('</footer></main></body></html>');
  return b.toString();
}
