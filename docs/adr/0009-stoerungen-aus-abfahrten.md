# ADR 0009: Störungen aus den Abfahrtsantworten (Variante A)

**Status:** angenommen (Phase 3/4, Störungen)

## Kontext

Das Konzept (§3.1 C) verlangt Störungsmeldungen für die Favoriten, ein
Badge auf Abfahrten, eine Detailansicht und „Alles im Lot“. Zwei Quellen
kamen in Frage:

- **A:** Die OJP-2.0-Antworten auf Abfahrtsabfragen enthalten im
  `StopEventResponseContext` bereits die vollständigen SIRI-SX-Meldungen
  (`PtSituation`), auf die die Abfahrten verweisen.
- **B:** der separate SIRI-SX-Feed von opentransportdata.swiss (alle
  Störungen der Schweiz).

## Entscheid

Variante A. Variante B ist in [docs/TODO.md](../TODO.md) für später
festgehalten.

1. `ojp_client` liest `PtSituation` (`Situation`): Texte (Kurztext, Grund,
   Beschreibung, Folgen, Empfehlung, Dauer), Gültigkeit, Publikations-
   fenster, Ursache, Schweregrad, Priorität, geplant, betroffene Linien und
   Haltestellen. Doppelte Meldungen werden über die Situationsnummer
   zusammengeführt (höchste Version). Bevorzugt wird die Information für
   die Perspektive `general`.
2. **Sprache:** Die Anfrage enthält `siri:ServiceRequestContext/siri:Language`
   (App-Sprache, sonst Systemsprache, sonst Deutsch). Ohne diese Angabe
   liefert die API nur Deutsch; mit ihr kommen die Texte übersetzt (FR, IT,
   EN – in Echtdaten geprüft).
3. **Filter:** Gezeigt werden nur Meldungen mit Text, im Publikations-
   fenster und nicht vollständig vorbei. Eine Abfahrt trägt eine Meldung
   nur, wenn diese zur Abfahrtszeit gilt.
4. **Ursache:** Aus dem SIRI-`AlertCause`; ist er `undefinedAlertCause`,
   aus Stichwörtern im Grundtext (de/fr/it/en). Sechs Gruppen mit eigener
   Illustration: Baustelle, Wetter, Technik, Unfall (neutral), Veranstaltung,
   Allgemein.
5. **Anzeige:** Karten oben auf der Tafel, antippbare Abfahrten mit
   Störung, Hinweis auf der Favoriten-Karte, Tab „Störungen“ mit allen
   Meldungen der Favoriten (laufende zuerst, „Betrifft …“), Zahl der
   laufenden Störungen am Tab, Detailblatt mit Illustration, Abschnitten,
   Linien-Schildern und Haltestellen.
6. Meldungen werden mit der Tafel im Offline-Speicher abgelegt. Der Tab
   nutzt die Tafeln über den bestehenden Cache – keine zusätzlichen
   Abfragen, keine neuen Daten an Dritte.
7. Der Demo-Fahrplan hat drei Beispielmeldungen (Umzug in Bern, Sturm auf
   dem Vierwaldstättersee, Bauarbeiten am Wochenende in Zürich) in vier
   Sprachen.

## Nachtrag: „Störung behoben“

Övi merkt sich laufende Störungen der Favoriten (`disruptions.memory.v1`,
nur lokal). Fehlt eine beim nächsten **vollständigen** Stand (alle
Favoriten-Tafeln frisch geladen, kein Fehler, kein Offline-Stand), gilt sie
als behoben: Karte „Behoben“ mit hochgeklappter Schranke, Övi rollt herein,
ein grüner Haken ploppt auf. Sie bleibt 12 Stunden oder bis zum Ausblenden.
Geplante Störungen, die nie begonnen haben, und Störungen entfernter
Favoriten zählen nicht. Die Beobachtung läuft über die Tab-Leiste, also
auch, ohne dass der Tab offen ist.

## Befunde aus den Echtdaten (3. Dezember 2026)

- In Biel verwiesen **alle** Abfahrten auf eine abgelaufene Meldung ohne
  Text. Ohne Filter wäre jede Abfahrt als „Störung“ markiert gewesen.
- Geplante Bauarbeiten (z. B. Bern–Thun ab Samstag) kommen schon Tage
  vorher mit und hängen an heutigen Abfahrten.
- Lugano: Ursache `undefinedAlertCause`, Grundtext „Motivo è una
  manifestazione“ → Veranstaltung. Eine eigene Meldung nennt die
  Ersatzhaltestelle („ALLA CORSIA C“).
- Sprachattribute kommen gross geschrieben (`xml:lang="FR"`).

## Folgen

- Grenze: Nur Störungen, die die nächsten Abfahrten an den eigenen
  Haltestellen betreffen. Weiter entfernte oder späte Störungen fehlen
  (→ Variante B).
- Benachrichtigungen bei neuen Störungen folgen mit den Routinen.
- Die Schnittstelle `DepartureSource` liefert jetzt Abfahrten und
  Meldungen zusammen (`StopDepartures`).
