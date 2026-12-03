# Für später vorgemerkt

Aufgaben, die bewusst verschoben sind. Erledigtes wird gestrichen und mit
Commit bzw. ADR verlinkt.

## Störungen schweizweit über SIRI-SX (Variante B)

**Stand heute (Variante A, ADR 0009):** Övi kennt nur die Störungen, die
bei den Abfahrtsabfragen an den eigenen Haltestellen mitkommen
(`Situations` im OJP-`StopEventResponseContext`).

**Später:** zusätzlich den SIRI-SX-Feed von opentransportdata.swiss nutzen.

- Vorteil: alle Störungen der Schweiz, auch geplante in den nächsten
  Wochen und auf Linien, die gerade nicht an den eigenen Haltestellen
  abfahren. Ermöglicht „Alle in meinen Regionen“ (Konzept §4.4).
- Aufwand: eigener API-Key (separates Produkt), grosse XML-Mengen, auf dem
  Gerät filtern oder besser über den geplanten Mini-Proxy bzw. das Backend
  (Roadmap v1.x/v2) vorfiltern und cachen.
- Vorbereitet: Meldungen haben ein eigenes Fachmodell (`Disruption`) und
  werden über die Situationsnummer zusammengeführt; eine zweite Quelle
  lässt sich daneben einhängen (z. B. ein `DisruptionSource`, dessen
  Ergebnisse `collectDisruptions` mit denen der Tafeln vereint).
- Offene Fragen: Nutzungsbedingungen und Kontingent des SIRI-SX-Feeds,
  Aktualisierungsrhythmus, Datenschutz (nur Regionen/Linien senden, nie
  Standort).

## Weitere

- Störungen: Animation „Störung behoben“ (gesehene Meldungen lokal merken,
  Absperrung wird weggeräumt, grüner Haken).
- Störungen: Benachrichtigungen bei neuen Meldungen (mit den Routinen).

- Wetter: echte Open-Meteo-Erfolgsantwort als Fixture aufzeichnen (ADR 0008).
- Wetter für mehrere Orte (z. B. Zuhause und Büro).
- Standort und Wetter auf echten Geräten testen (Android und iOS).
