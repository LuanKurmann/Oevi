# Test-Fixtures

Diese Antworten sind **synthetisch** und nach der OJP-2.0-Spezifikation
(Schema `http://www.vdv.de/ojp`, Version 2.0) aufgebaut. Sie decken gezielt
Sonderfälle ab: Verspätung, Gleisänderung, Ausfall (`Cancelled`,
`NotServicedStop`), Störungsbezüge, Fahrten über Mitternacht, Zeitzonen-Offsets,
andere Namespace-Präfixe, ältere OJP-1.0-Feldnamen, unvollständige und doppelte
Einträge sowie Fehlerantworten.

## Echte Antworten (`real_*.xml`)

Aufgezeichnet am 3. Dezember 2026 gegen `https://api.opentransportdata.swiss/ojp20`
und danach **gekürzt und anonymisiert**: ohne `ResponseMessageIdentifier`,
`ProducerRef` ersetzt, Antwort-Zeitstempel normalisiert, Ergebnis-IDs
durchnummeriert, `OperatingDays`, `Attribute` und Auslastung entfernt, nur
wenige Ergebnisse. Der API-Key steht nirgends drin.

| Datei | Inhalt |
|---|---|
| `real_lir_zuerich_hb.xml` | Suche „Zürich HB“: SLOIDs, Tram/Bus-Haltestellen |
| `real_lir_guetsch.xml` | Suche „Gütsch“: Bergbahn ohne Kurzbezeichnung |
| `real_lir_geo_bellevue.xml` | Umkreissuche Zürich Bellevue (1 km) |
| `real_lir_geo_empty.xml` | Umkreissuche ohne Treffer (ohne ErrorCondition) |
| `real_ser_zuerich_hb.xml` | IR/IC/S-Bahn, Echtzeit, Gleis `43/44` → `43` |
| `real_ser_geneve.xml` | Ausfall (`NotServicedStop`), Extrazug, Gleis `1A-D` |
| `real_ser_luzern_bahnhofquai.xml` | Schiff `BAT` ohne Echtzeit |
| `real_ser_vitznau.xml` | Zahnradbahn `CC` und Schiff |
| `real_ser_guetsch.xml` | Standseilbahn `FUN` |
| `real_ser_grindelwald_terminal.xml` | Gondelbahn `GB` und Regionalzug |
| `real_ser_lausanne_flon.xml` | Metro m1/m2 |
| `real_ser_lugano_centro.xml` | Bus mit Störungsbezug und `Situations` |
| `real_ser_bern_zytglogge.xml` | Tram und Bus mit Kanten |
| `real_ser_unknown_stop.xml` | unbekannte ID → `STOPEVENT_NOEVENTFOUND` |
| `real_ser_biel_situations_fr.xml` | Störungsmeldungen auf Französisch, darunter eine abgelaufene ohne Text, auf die alle Abfahrten verweisen |
| `real_ser_lugano_situations_it.xml` | Störungen auf Italienisch: Ersatzhaltestelle, Veranstaltung mit `undefinedAlertCause` |
| `real_ser_bern_situations_de.xml` | geplante Bauarbeiten (deutsch) |

In den Störungs-Fixtures sind die betroffenen Haltestellen auf drei pro
Linie gekürzt.

Jeder Fehler, der in der Praxis auftritt, bekommt eine eigene Fixture.
Tests laufen nie gegen das echte Netz.

### Verbindungen (`real_trip_*.xml`)

Aufgezeichnet am 5. Dezember 2026 über den Övi-Server (`OJPTripRequest`),
gekürzt wie oben (zusätzlich ohne `Places`, Zugnummern, CO₂-Angaben und
Auslastung), IDs als `T1`, `T2`, …

| Datei | Inhalt |
|---|---|
| `real_trip_fischermaetteli_zuerich.xml` | Bus 17 → Fussweg → IC, Echtzeit, eine Störung (IC1) |
| `real_trip_geo_arrive.xml` | Ab Position („Mein Standort“, `ContinuousLeg`), Ankunftszeit, S-Bahn |
| `real_trip_lugano_biel_fr.xml` | Französisch, Standseilbahn, zwei Umstiege |
