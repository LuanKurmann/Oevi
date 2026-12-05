# ADR 0012: Övi-Server als Proxy (Dokploy)

**Status:** angenommen

## Kontext

Bisher steckte der API-Schlüssel von opentransportdata.swiss im APK. Jeder
kann ihn auslesen, und alle Installationen teilen sich 50 Anfragen pro
Minute und 20 000 pro Tag. Schon wenige Dutzend offene Tafeln
(Aktualisierung alle 30 s) und die Hintergrundprüfung der Routinen
(ADR 0011) reichen dafür nicht. Gehostet wird auf einem VPS von Infomaniak
(Schweiz) mit Dokploy, deployt aus `main`.

## Entscheid

1. **Eigenes, kleines Dart-Programm** in `server/` (shelf, http, xml),
   bewusst ausserhalb des Pub-Workspaces der App, damit Docker ohne Flutter
   baut. Image aus `dart compile exe` auf `scratch`, rund 18 MB, ohne Shell,
   als Benutzer 65534, mit eingebauter Gesundheitsprüfung.
2. **Unsichtbarer Proxy statt eigener Schnittstelle.** Die App schickt
   dieselben OJP-Anfragen an `/ojp`; der Server lässt nur Abfahrten und
   Haltestellensuche durch, hängt den Schlüssel an und gibt die Antwort
   unverändert zurück. In der App ändert sich nur der Endpunkt
   (`OEVI_SERVER`). Eine eigene JSON-Schnittstelle wäre schlanker, hätte
   aber zwei Parser (App und Server) bedeutet.
3. **Zwischenspeicher mit Bündelung.** Schlüssel ist die Anfrage ohne
   Zeitstempel und Nachrichten-Kennung, so fallen gleiche Anfragen vieler
   Geräte zusammen (Abfahrten 20 s, Suche 1 h, Wetter 15 min). Laufen gleiche
   Anfragen gleichzeitig, geht nur eine hinaus. Bei Limit oder Störung gibt es
   bis 10 min alte Antworten.
4. **Limits:** 45/min und 19 000/Tag an die Fahrplan-API, 60/min je Gerät.
   **Kein App-Token:** Es liesse sich wie der Schlüssel aus dem APK lesen und
   gäbe nur Scheinsicherheit; die Limits schützen wirksam.
5. **Wetter über den Server:** Open-Meteo sieht nicht mehr die IP-Adressen
   der Geräte; Koordinaten werden auf 2 Stellen gerundet.
6. **Datenschutz:** kein Zugriffsprotokoll, IP-Adressen nur flüchtig im
   Speicher (Limit je Gerät, höchstens 1 min), keine Haltestellen oder
   Koordinaten im Log. Server in der Schweiz.
7. **Monitoring:** `/stats` (JSON) und `/metrics` (Prometheus) mit
   `STATS_TOKEN`; Warnungen per Webhook (80 % des Kontingents nach eigener
   Zählung und nach den `X-Quota-*`-Headern der API, Minutenlimit, 429,
   abgelehnter Schlüssel, Fehlerserien). Dazu Dokploy-Monitoring und
   optional Uptime Kuma.

## Folgen

- Ein Server mehr, den es zu betreiben gilt (Updates über Dokploy beim Push).
- Der Zwischenspeicher liegt im Speicher eines Containers: bei mehreren
  Instanzen bräuchte es Redis. Für den Anfang reicht eine Instanz.
- Ein eigener Schlüssel mit höherem Kontingent für den Server sollte vor
  einer öffentlichen Veröffentlichung bei opentransportdata.swiss angefragt
  werden (docs/TODO.md).
