# Test-Fixtures

Diese Antworten sind **synthetisch** und nach der OJP-2.0-Spezifikation
(Schema `http://www.vdv.de/ojp`, Version 2.0) aufgebaut. Sie decken gezielt
Sonderfälle ab: Verspätung, Gleisänderung, Ausfall (`Cancelled`,
`NotServicedStop`), Störungsbezüge, Fahrten über Mitternacht, Zeitzonen-Offsets,
andere Namespace-Präfixe, ältere OJP-1.0-Feldnamen, unvollständige und doppelte
Einträge sowie Fehlerantworten.

**Sobald ein API-Key vorliegt**, werden echte Antworten von
opentransportdata.swiss aufgezeichnet, anonymisiert (keine Request-IDs,
Zeitstempel normalisiert) und als zusätzliche Fixtures ergänzt. Jeder Fehler,
der in der Praxis auftritt, bekommt eine eigene Fixture.
