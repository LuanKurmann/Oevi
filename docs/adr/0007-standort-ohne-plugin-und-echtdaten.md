# ADR 0007: Standort über eigenen Plattformkanal, Erkenntnisse aus Echtdaten

**Status:** angenommen (Phase 1, „In der Nähe“)

## Kontext

„In der Nähe“ (Konzept §3.1 A) braucht den Gerätestandort. Das übliche Paket
`geolocator` (MIT) bindet auf Android `com.google.android.gms:play-services-location`
ein, also proprietäre Google-Bibliotheken. Das passt nicht zu einer
GPL-3.0-App ohne Drittanbieter-SDKs und verhindert z. B. F-Droid.

Ausserdem wurde `ojp_client` erstmals gegen die echte OJP-2.0-API von
opentransportdata.swiss getestet (3. Dezember 2026).

## Entscheid

1. **Eigener Methodenkanal `ch.oevi/location`** statt Plugin:
   Android nutzt nur den System-`LocationManager` (Netzwerk, „fused“ des
   Systems, GPS; 15 s Zeitlimit), iOS `CLLocationManager` mit
   `kCLLocationAccuracyHundredMeters`. Nur „When In Use“, kein
   Hintergrund-Standort. Methoden: `permissionStatus`, `requestPermission`,
   `isServiceEnabled`, `currentPosition`, `openAppSettings`,
   `openLocationSettings`.
2. **Einwilligung in der App zuerst:** Övi erklärt, wozu der Standort dient,
   erst dann kommt der Systemdialog. Ist die Erlaubnis schon erteilt, sucht
   „In der Nähe“ beim Öffnen direkt.
3. **Datenschutz:** Die genaue Position bleibt im Arbeitsspeicher, solange
   die Ansicht offen ist (Entfernungen werden lokal berechnet). An die API
   geht nur die auf 3 Stellen (≈ 100 m) gerundete Position. Nichts wird
   gespeichert.
4. **Umkreis:** zuerst 1 km, ohne Treffer 5 km. Höchstens 12 Treffer, nach
   Luftlinie sortiert. Der Demo-Fahrplan liefert ohne Treffer im Umkreis die
   sechs nächsten Demo-Haltestellen.
5. **`data/` darf `package:flutter/services.dart`** importieren
   (Plattformkanäle sind kein UI). Der Architekturtest wurde entsprechend
   präzisiert.

## Erkenntnisse aus den Echtdaten (und Folgen im Code)

- Haltestellen-IDs sind SLOIDs (`ch:1:sloid:3000`); alte DIDOK-Nummern
  (`8503000`) funktionieren für Abfahrten weiterhin.
- Zahnradbahnen, Standseilbahnen und Gondelbahnen kommen alle als
  `telecabin` + `FunicularSubmode=funicular`. Unterscheidbar nur über die
  Kurzbezeichnung der Abfahrt (`CC`, `FUN`, `GB`, `LB`, `PB`, `SL`).
  Die Haltestellensuche liefert keine Kurzbezeichnung → dort vorsichtig
  „Luftseilbahn“. Nachtrag: Sobald eine Tafel frisch geladen ist,
  übernehmen Favoriten und Suchverlauf die genaueren Verkehrsmittel aus den
  Abfahrten (`refineModes`), z. B. Zahnradbahn statt Luftseilbahn oder
  zusätzlich S-Bahn.
- Schiffe und Bergbahnen haben als `PublishedServiceName` interne Nummern
  (`3600`, `2510`). Övi zeigt dann die Produktkategorie (`BAT`, `FUN`, …).
- Gleisangaben werden oft nur präzisiert (`41/42` → `42`, `7` → `7AB`).
  Das gilt nicht mehr als Gleisänderung; `2` → `1A-D` schon.
- Unbekannte Haltestellen-IDs liefern `STOPEVENT_NOEVENTFOUND`, also eine
  leere Tafel statt eines Fehlers. Demo-IDs (`demo:`) fragt die App darum
  gar nicht erst an.
- Störungsmeldungen haben teils `xml:lang="DE"` (gross) → Sprachvergleich
  ohne Gross-/Kleinschreibung.
- Antwortzeiten 0,4–1,1 s; eine Tafel mit 20 Abfahrten ist ~65 KB gross
  (viel davon Betriebstage-Muster und Attribute). `IncludeOperatingDays`
  ignoriert der Server an jeder Position. Mit gzip, das der HTTP-Client
  von sich aus anfordert, sind es nur ~6 KB.
- Limits (Antwort-Header): 50 Abfragen pro Minute, 20 000 pro Tag je Key,
  siehe docs/ENTWICKLUNG.md.
- Zeiten kommen in UTC (`…Z`), Antwort-Zeitstempel mit `+01:00`.

## Folgen

- Keine zusätzliche Abhängigkeit, aber eigener nativer Code (Kotlin/Swift),
  der nur auf echten Geräten wirklich geprüft werden kann. Die Dart-Seite
  ist vollständig getestet (gemockter Kanal).
- Echte, gekürzte und anonymisierte Antworten liegen in
  `packages/ojp_client/test/fixtures/real_*.xml` und
  `test/screenshots/real_data/`.
