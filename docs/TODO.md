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

## Key-Schutz und Kontingent (vor dem Release)

Gratis-Key: 50 Abfragen pro Minute, 20 000 pro Tag – für **alle**
Installationen zusammen, weil der Key im APK steckt (und auslesbar ist).
Schon wenige Dutzend gleichzeitig offene Tafeln (Aktualisierung alle 30 s)
reichen für das Minutenlimit. Vor einer öffentlichen Verteilung: Mini-Proxy
(Roadmap v1.x) mit eigenem Key, Caching je Haltestelle (z. B. 20 s) und
Drosselung; die App spricht dann nur den Proxy an (`OJP_ENDPOINT`).

## Widgets (nach ADR 0010)

- iOS: Erweiterungs-Target in Xcode anlegen und auf einem Gerät prüfen
  (`ios/OeviWidgets/README.md`).
- Beide Plattformen auf echten Geräten testen (Grössen, Dunkelmodus,
  Countdown, Deep Link, Neuzeichnen nach Abfahrten).
- Störungs-Widget, Pendel-Widget und Sperrbildschirm-Varianten.
- Optional Hintergrundaktualisierung (WorkManager/BackgroundTasks) – erst mit
  dem Mini-Proxy, sonst sprengt sie das API-Kontingent.
- Wetterszene als Widget-Hintergrund (Konzept §4.2.6).

## Pendel-Routinen (nach ADR 0011)

- Auf echten Geräten prüfen: Erlaubnis, Hintergrundprüfung (Android
  WorkManager, iOS BGAppRefreshTask), Antippen der Mitteilung.
- Ruhezeiten (z. B. keine Mitteilungen nachts) und Mitteilung bei neuen
  Störungen ohne passende Abfahrt.
- `workmanager_android` auf eine Version mit „Built-in Kotlin“ heben,
  sobald verfügbar (Flutter warnt beim Bauen).
- Pendel-Widget mit Ampel (Konzept §3.1 E) und Routine-Animation (§4.2).
- Widget aus dem Hintergrund aktualisieren (eigener Kanal ist dort nicht
  registriert).

## Weitere


- Wetter für mehrere Orte (z. B. Zuhause und Büro).
- Standort und Wetter auf echten Geräten testen (Android und iOS).
