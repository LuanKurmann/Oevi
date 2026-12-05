# Für später vorgemerkt

Aufgaben, die bewusst verschoben sind. Erledigtes wird gestrichen und mit
Commit bzw. ADR verlinkt.

## Störungen schweizweit über SIRI-SX (Variante B)

**Stand heute (Variante A, ADR 0009):** Övi kennt nur die Störungen, die
bei den Abfahrtsabfragen an den eigenen Haltestellen mitkommen
(`Situations` im OJP-`StopEventResponseContext`).

**Später:** zusätzlich den SIRI-SX-Feed von opentransportdata.swiss nutzen.

**Stand 5.12.2026:** Der Server ist vorbereitet (`server/lib/src/siri_sx.dart`,
`GET /disruptions`): Er holt die Feeds `…/la/siri-sx-unplanned` und
`…/la/siri-sx-planned` alle 5 Minuten, je mit eigenem Token
(`SIRI_SX_UNPLANNED_API_KEY`, `SIRI_SX_PLANNED_API_KEY` in Dokploy), und
filtert nach Linien und Haltestellen. Offen: Tokens in Dokploy eintragen,
Parser gegen echte Antworten prüfen, dann die App anbinden (Störungs-Tab,
Routinen).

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

## Övi-Server (nach ADR 0012)

- Eigenen API-Schlüssel für den Server anlegen und bei
  opentransportdata.swiss ein höheres Kontingent anfragen; den
  Entwicklungsschlüssel danach nur noch lokal nutzen.
- Nach dem ersten Deployment: Trefferquote unter `/stats` beobachten,
  `CACHE_DEPARTURES_SECONDS` und Limits anpassen.
- Bei mehreren Instanzen: gemeinsamer Zwischenspeicher (Redis).
- Optional: App-Bestätigung (Play Integrity, App Attest), falls Missbrauch
  auftritt.

## Widgets (nach ADR 0010)

- iOS: Erweiterungs-Target in Xcode anlegen und auf einem Gerät prüfen
  (`ios/OeviWidgets/README.md`).
- Beide Plattformen auf echten Geräten testen (Grössen, Dunkelmodus,
  Countdown, Deep Link, Neuzeichnen nach Abfahrten).
- Sperrbildschirm-Varianten auf iOS (accessoryRectangular/Circular).
- Optional Hintergrundaktualisierung (WorkManager/BackgroundTasks) – erst mit
  dem Mini-Proxy, sonst sprengt sie das API-Kontingent.
- Wetterszene als Widget-Hintergrund (Konzept §4.2.6).

## Pendel-Routinen (nach ADR 0011)

- Auf echten Geräten prüfen: Erlaubnis, Hintergrundprüfung (Android
  WorkManager, iOS BGAppRefreshTask), Antippen der Mitteilung.
- Mitteilung bei neuen Störungen ohne passende Abfahrt (Ruhezeiten sind
  umgesetzt).
- `workmanager_android` auf eine Version mit „Built-in Kotlin“ heben,
  sobald verfügbar (Flutter warnt beim Bauen).
- Routine-Animation beim Anlegen (Konzept §4.2: Wochentage „stempeln“).
- Widget aus dem Hintergrund aktualisieren (eigener Kanal ist dort nicht
  registriert).

## Weitere


- Wetter für mehrere Orte (z. B. Zuhause und Büro).
- Standort und Wetter auf echten Geräten testen (Android und iOS).
