# Övi – Konzept

> Status: Entwurf v0.1 · Stand: 03.12.2026
> Övi ist eine schlanke, verspielte und datenschutzfreundliche ÖV-Begleiter-App für die Schweiz.

---

## 1. Vision

**Övi zeigt dir in einer Sekunde, wann dein Tram, Bus oder Zug fährt und ob etwas schiefläuft, ohne Konto, ohne Tracking und ohne Werbung.**

Övi ersetzt nicht die SBB-App und kein Ticketing. Övi ist der schnelle, freundliche Begleiter für den Alltag:
ein Blick aufs Widget, und du weisst Bescheid.

### Leitprinzipien

| Prinzip | Bedeutung |
|---|---|
| **Schnell** | Der wichtigste Inhalt (nächste Abfahrten) ist in ≤ 1 Tap bzw. direkt auf dem Homescreen sichtbar. |
| **Verspielt & schön** | Illustrationen, animierte Piktogramme und Mikroanimationen statt einer trostlosen Liste. |
| **Privat by Design** | Keine Konten, kein Tracking, keine Drittanbieter-SDKs. Daten bleiben auf dem Gerät. |
| **Ehrlich** | Unsichere Daten (z. B. Prognosen) werden als solche gekennzeichnet. Keine Dark Patterns. |
| **Zugänglich** | WCAG 2.2 AA, Screenreader, grosse Schrift, reduzierte Bewegung. |
| **Erweiterbar** | Start ohne Backend, Architektur aber offen für Proxy oder Backend. |

### Zielgruppe

- **Pendlerinnen und Pendler** mit festen Routinen (Hauptzielgruppe)
- Gelegenheitsnutzende in Städten (Tram/Bus)
- Touristinnen und Touristen (EN-Oberfläche)

---

## 2. Entscheidungen auf einen Blick

| Thema | Entscheidung |
|---|---|
| Plattformen | iOS + Android |
| Mindestversionen | iOS 17, Android 10 (API 29) |
| Framework | Flutter (Dart), Homescreen-Widgets nativ (SwiftUI/WidgetKit, Kotlin/Jetpack Glance) |
| Architektur | Feature-First Clean Architecture mit Riverpod |
| Datenquelle | [opentransportdata.swiss](https://opentransportdata.swiss) (OJP 2.0 für Haltestellen/Abfahrten, SIRI-SX für Störungen) |
| Backend | Zum Start keines. Architektur vorbereitet für einen späteren Mini-Proxy bzw. ein Backend |
| API-Key | Zum Start obfuskiert in der App, später über einen Proxy (z. B. Cloudflare Worker) |
| Benachrichtigungen | Lokal, auf Basis von Pendel-Routinen (Zeitfenster) |
| Sprachen | DE, FR, IT, EN |
| Design | Modern & verspielt, Material 3 als Basis, eigene Illustrationen, Rive/Lottie-Animationen |
| Telemetrie | Keine (kein Analytics, kein Crash-Reporting) |
| Standort | Optional, nur nach Einwilligung, nur während der Nutzung, nie gespeichert |
| Barrierefreiheit | WCAG 2.2 AA |
| Modell | Gratis, keine Werbung (optional später ein Trinkgeld-In-App-Kauf) |
| Lizenz | GPL-3.0 |

---

## 3. Funktionsumfang

### 3.1 MVP (v1.0)

#### A) Abfahrten & Haltestellen

- Haltestellensuche (Name, Tippfehler-tolerant, zuletzt gesucht)
- „In der Nähe“ (optional, mit Standort-Einwilligung)
- Abfahrtstafel einer Haltestelle:
  - Linie mit Farbe und Verkehrsmittel-Piktogramm (Zug, Tram, Bus, Schiff, Seilbahn, …)
  - Ziel, geplante Zeit, Echtzeit-Prognose, Verspätung, Gleis/Kante (inkl. Gleisänderung)
  - Ausfälle deutlich markiert
  - Countdown („in 3′“) für Abfahrten in den nächsten 60 Minuten
  - Filter nach Linie/Richtung/Verkehrsmittel
- Pull-to-Refresh, automatisches Refresh im Vordergrund (alle 30 s, nur solange sichtbar)

#### B) Favoriten

- Haltestellen als Favoriten, optional mit Filter (z. B. „Tram 9 Richtung Hirzenbach“)
- Eigene Namen und Emojis/Icons („🏠 Zuhause“, „💼 Büro“)
- Sortierbar per Drag & Drop
- Speicherung nur lokal

#### C) Störungen

- Störungsmeldungen (SIRI-SX) für Favoriten und Routinen
- Störungs-Badge auf Abfahrten und Favoriten
- Detailansicht: Beschreibung, betroffene Linien/Abschnitte, Gültigkeit, Empfehlungen (falls vorhanden)
- Übersicht „Alles im Lot 🌞“ als illustrierter Leerzustand, wenn keine Störung vorliegt

#### D) Pendel-Routinen & Benachrichtigungen

- Routine = Haltestelle (+ optionaler Linien-/Richtungsfilter) + Wochentage + Zeitfenster
  Beispiel: *Mo–Fr, 07:05–07:30, Bern, S-Bahn Richtung Thun*
- Vor und während des Zeitfensters prüft Övi im Hintergrund:
  - Verspätung über einem Schwellwert (einstellbar, Standard 3 min)
  - Ausfall
  - Gleisänderung
  - Neue Störungsmeldung für die betroffene Linie
- Lokale Benachrichtigung, ohne Server. Deduplizierung, damit dieselbe Meldung nicht mehrfach kommt.
- Ruhezeiten respektieren, Benachrichtigungen pro Routine pausierbar („heute Homeoffice“)

> **Ehrliche Einschränkung:** iOS (`BGAppRefreshTask`) und Android (WorkManager, min. 15 min) garantieren keine exakten Ausführungszeitpunkte.
> Övi plant Prüfungen gezielt in die Zeitfenster, kann aber nicht jede Änderung minutengenau melden.
> Das wird in der App transparent erklärt. Eine zuverlässige Push-Lösung ist erst mit einem Backend möglich (siehe §9 Roadmap).

#### E) Homescreen-Widgets

| Widget | Grössen | Inhalt |
|---|---|---|
| **Abfahrten** | klein, mittel, gross | Nächste 2/4/6 Abfahrten einer Haltestelle (mit Filter), Verspätung, Gleis |
| **Pendeln** | klein, mittel | Nächste Abfahrt der aktiven Routine mit Status-Ampel (🟢 pünktlich / 🟡 verspätet / 🔴 Ausfall/Störung) |
| **Störungen** | klein, mittel | „Alles ok“ bzw. Liste der betroffenen Favoriten-Linien |
| **Sperrbildschirm** | iOS: rectangular/circular/inline · Android: kleines Widget | Nächste Abfahrt + Countdown |

- **iOS 17:** interaktive Widgets (Refresh-Button, Favorit wechseln via `AppIntent`)
- **Android:** Jetpack Glance, Konfigurations-Activity für Haltestelle/Filter
- Countdowns laufen ohne Netz weiter (Timeline-Einträge bzw. Chronometer)
- Klare Anzeige „Stand: 07:12“, damit veraltete Daten erkennbar sind

#### F) Einstellungen & Rechtliches

- Sprache (System/DE/FR/IT/EN), Theme (System/Hell/Dunkel), Animationen (System/reduziert)
- Verspätungsschwellwert, Ruhezeiten
- „Meine Daten“: Übersicht aller lokal gespeicherten Daten, Export (JSON), **alles löschen**
- Datenschutzerklärung, Impressum, Open-Source-Lizenzen, Datenquellen-Attribution

### 3.2 Bewusst nicht im MVP

- Verbindungssuche A → B (v1.x, über OJP `TripRequest`)
- Tickets/Billette
- Konten, Synchronisation
- Live Activities / laufende Fahrt (v1.x)
- Server-Push

---

## 4. Design

### 4.1 Designsprache: „Freundlich unterwegs“

- **Basis:** Material 3 mit eigenem Theme, auf iOS an die Plattformkonventionen angepasst (Navigation, Haptik, Scroll-Physik)
- **Farbe:** frische, warme Primärfarbe (Vorschlag: ein sattes Petrol/Türkis) und ein Akzent in Apricot. Linienfarben stammen aus den Daten. Alle Kombinationen werden auf Kontrast ≥ 4.5:1 geprüft
- **Formen:** weiche Radien (16–24 dp), „Ticket“-artige Karten mit Perforationsdetail als Wiedererkennungsmerkmal
- **Typografie:** eine gut lesbare Sans mit tabellarischen Ziffern für Zeiten (z. B. *Inter* oder *Manrope*, lokal gebündelt, keine Google-Fonts-Abrufe zur Laufzeit)
- **Dark Mode:** von Anfang an vollwertig, nicht nur invertiert

### 4.2 Verspieltheit (gezielt, nicht störend)

| Element | Umsetzung |
|---|---|
| **Animierte Verkehrsmittel-Piktogramme** | Rive-Animationen: Tram „rollt“ beim Laden, Bus blinkt beim Einfahren, Schiff schaukelt sanft |
| **Illustrierte Leerzustände** | „Noch keine Favoriten“ (Övi-Maskottchen mit Fernglas), „Keine Störungen“ (Sonne über Gleisen), „Offline“ (Schnecke mit Funkmast) |
| **Maskottchen** | Optional: kleine, freundliche Figur (z. B. ein stilisiertes Tram-Wesen „Övi“) für Onboarding und Leerzustände |
| **Mikroanimationen** | Countdown-Ziffern „flippen“ wie eine Fallblattanzeige, Favorit-Herz mit kleinem Konfetti, sanftes Pulsieren bei „fährt jetzt ab“ |
| **Feier-Momente** | Erste Routine angelegt → kurze Konfetti-Animation, Pünktlichkeits-Streak („5 Tage pünktlich ins Büro 🎉“, rein lokal) |
| **Haptik** | Leichtes Feedback bei Favorisieren, Refresh und Swipe-Aktionen |

**Regeln:**
- Animationen ≤ 400 ms, nie blockierend
- `MediaQuery.disableAnimations` bzw. System-Einstellung „Bewegung reduzieren“ → statische Varianten
- Illustrationen als Vektor (SVG/Rive), damit sie klein bleiben und in Dark Mode umgefärbt werden können
- Widgets bleiben ruhig und sachlich (Systemlimits, Lesbarkeit), dürfen aber Piktogramme und Farbe nutzen

### 4.3 Informationsarchitektur

```
Tab-Leiste
├── 🏠 Heute        – Routinen-Status, Favoriten-Karten mit nächsten Abfahrten, Störungsbanner
├── 🔍 Suchen       – Haltestellensuche, In der Nähe, Verlauf
├── ⚠️ Störungen    – Meine Störungen / Alle in meinen Regionen
└── ⚙️ Mehr         – Routinen, Einstellungen, Meine Daten, Rechtliches
```

Onboarding (3 Screens, überspringbar): Willkommen → erste Favorit-Haltestelle wählen → optional Benachrichtigungen erlauben (mit Erklärung *warum*, erst wenn eine Routine angelegt wird).

### 4.4 Design-Deliverables

1. Moodboard + Farb-/Typo-Tokens
2. Figma-Komponentenbibliothek (Karten, Abfahrtszeile, Badges, Leerzustände)
3. Screens für alle MVP-Flows, hell/dunkel, inkl. grösste Schriftgrösse
4. Widget-Mockups pro Grösse und Plattform
5. Rive-Dateien für Piktogramme und Maskottchen

Design-Tokens werden in Dart (`ThemeExtension`) sowie für die nativen Widgets in Swift/Kotlin aus **einer** Quelle generiert (`design/tokens.json`).

---

## 5. Technische Architektur

### 5.1 Überblick

```
┌──────────────────────────── Flutter-App ────────────────────────────┐
│                                                                     │
│  presentation/  (Widgets, Screens, Riverpod-Notifier)              │
│        │                                                            │
│  application/   (Use Cases: GetDepartures, CheckRoutine, …)         │
│        │                                                            │
│  domain/        (Entities, Value Objects, Repository-Interfaces)    │
│        │                                                            │
│  data/          (Repository-Implementierungen)                      │
│     ├── remote: OjpClient, SiriSxClient  ──► TransportGateway       │
│     └── local:  Drift (SQLite), SharedStore (App Group / DataStore) │
│                                                                     │
└───────────────┬───────────────────────────────┬─────────────────────┘
                │ Platform Channel / home_widget │ WorkManager / BGTask
        ┌───────▼────────┐               ┌───────▼──────────┐
        │ iOS WidgetKit  │               │ Android Glance   │
        │ (SwiftUI)      │               │ (Kotlin)         │
        └────────────────┘               └──────────────────┘

TransportGateway (Interface)
  ├── DirectOpenTransportDataGateway   ← MVP: direkt zu api.opentransportdata.swiss
  └── ProxyGateway                     ← später: eigener Proxy/Backend
```

### 5.2 Projektstruktur (Feature-First)

```
lib/
├── app/                    # App-Root, Router (go_router), Theme, l10n
├── core/                   # Result-Typ, Fehler, Clock, Logger (nur lokal, ohne PII)
├── design_system/          # Tokens, Komponenten, Animationen, Illustrationen
├── features/
│   ├── departures/         # domain / data / application / presentation
│   ├── stops/
│   ├── favorites/
│   ├── disruptions/
│   ├── routines/
│   ├── widgets_bridge/     # Synchronisation der Widget-Daten
│   └── settings/
└── main.dart
ios/OeviWidgets/            # WidgetKit-Extension (SwiftUI)
android/app/src/main/.../widget/  # Glance-Widgets (Kotlin)
packages/
└── ojp_client/             # Reines Dart-Paket: OJP/SIRI-SX XML ↔ Modelle (separat testbar)
```

### 5.3 Wichtige Bibliotheken

| Zweck | Paket |
|---|---|
| State/DI | `flutter_riverpod` + `riverpod_generator` |
| Routing | `go_router` |
| Modelle | `freezed`, `json_serializable` |
| HTTP | `dio` (Interceptors für Retry, Timeout, später Proxy) |
| XML (OJP/SIRI) | `xml` |
| Lokale DB | `drift` (SQLite, typisiert, migrierbar) |
| Widgets-Bridge | `home_widget` |
| Hintergrund | `workmanager` (Android) bzw. `BGTaskScheduler` über Platform Channel (iOS) |
| Notifications | `flutter_local_notifications` |
| Standort | `geolocator` (nur „while in use“) |
| Animationen | `rive`, `lottie` (sparsam) |
| i18n | `flutter_localizations` + ARB-Dateien (`gen-l10n`) |

**Regel:** Keine Pakete, die Daten an Dritte senden (Firebase, Analytics-SDKs, Werbe-SDKs). Neue Abhängigkeiten werden in einem PR-Check auf Netzwerkzugriffe und Lizenzkompatibilität mit GPL-3.0 geprüft.

### 5.4 Datenquelle opentransportdata.swiss

| Bedarf | API |
|---|---|
| Haltestellensuche (Name, Koordinaten) | OJP 2.0 `LocationInformationRequest` |
| Abfahrten inkl. Echtzeit | OJP 2.0 `StopEventRequest` |
| Störungen | SIRI-SX / Situations-API |
| (v1.x) Verbindungen | OJP 2.0 `TripRequest` |

- Alle Anfragen laufen über ein `TransportGateway`-Interface, damit später ohne App-Umbau auf einen Proxy umgestellt werden kann (Feature-Flag in der Remote-Konfiguration bzw. beim nächsten Release).
- **Rate-Limits:** Die Kontingente der Plattform werden vor der Implementierung in den aktuellen Nutzungsbedingungen geprüft. Die App schont sie aktiv:
  - Cache pro Haltestelle (30 s im Vordergrund, 2–5 min für Widgets)
  - Request-Deduplizierung (App, Widget und Hintergrund teilen sich den Cache)
  - Exponentielles Backoff bei 429/5xx
- **Attribution** gemäss Nutzungsbedingungen in App und Store-Text.

### 5.5 API-Key-Strategie

1. **MVP:** Key wird zur Build-Zeit über `--dart-define-from-file` injiziert (nie im Repo), im Binary obfuskiert. Ein separater Key pro Umgebung (dev/prod), damit ein geleakter Key schnell rotiert werden kann.
2. **Später:** Mini-Proxy (z. B. Cloudflare Worker, Region EU/CH), der
   - den Key serverseitig hält,
   - Antworten cached (entlastet die Rate-Limits stark, da viele Nutzende dieselben Haltestellen abfragen),
   - **keine** IP-Adressen oder Anfragedaten loggt,
   - optional XML → kompaktes JSON übersetzt (weniger Datenverbrauch).
3. **Noch später (optional):** Backend für echte Push-Benachrichtigungen (siehe §9).

### 5.6 Widgets: Datenfluss

Widgets dürfen nur selten neu laden (iOS: Systembudget, Android: Mindestintervalle). Deshalb:

1. Die App bzw. der Hintergrund-Task holt Abfahrten und schreibt einen **kompakten Snapshot** (JSON) in den geteilten Speicher (iOS App Group, Android DataStore).
2. Das native Widget rendert aus dem Snapshot eine **Timeline** (iOS) bzw. nutzt `Chronometer`-Countdowns (Android), sodass Countdowns ohne Netz weiterlaufen.
3. Zusätzlich darf die Widget-Extension selbst eine schlanke Abfrage machen (nativer Minimal-Client), wenn der Snapshot veraltet ist und das System ein Reload erlaubt.
4. Das Snapshot-Format ist versioniert und durch ein **gemeinsames JSON-Schema** abgesichert, das in Dart-, Swift- und Kotlin-Tests geprüft wird.

### 5.7 Hintergrundprüfung für Routinen

```
Routine aktiv heute?  ──nein──► nichts tun
   │ ja
Zeitfenster - 30 min erreicht?
   │ ja
Abfahrten + Störungen holen (gecacht, gedrosselt)
   │
Änderung relevant (Verspätung ≥ Schwelle, Ausfall, Gleiswechsel, neue Störung)?
   │ ja
Bereits gemeldet? (Hash aus Fahrt-ID + Art + Wert) ──ja──► nichts tun
   │ nein
Lokale Notification + Widget-Snapshot aktualisieren
```

Die Entscheidungslogik ist eine **reine Funktion** in `domain/`, vollständig ohne Plattformabhängigkeiten und dadurch umfassend testbar.

### 5.8 Fehler- & Offline-Verhalten

- `Result<T, Failure>`-Typ statt Exceptions über Schichtgrenzen hinweg
- Offline: letzter bekannter Stand mit Zeitstempel, illustrierter Offline-Hinweis
- Fehler werden nie als leere Tafel getarnt („Keine Abfahrten“ ≠ „Laden fehlgeschlagen“)

---

## 6. Datenschutz & Recht

> Hinweis: Dieses Kapitel ist ein technisch-organisatorisches Konzept und ersetzt keine Rechtsberatung. Vor dem Release sollten Datenschutzerklärung und Impressum juristisch geprüft werden.

### 6.1 Rechtsrahmen

- **Schweiz:** revidiertes Datenschutzgesetz (**revDSG/nDSG**, in Kraft seit 1.9.2023) und Datenschutzverordnung (DSV)
- **EU:** **DSGVO**, anwendbar, sofern sich die App auch an Personen in der EU richtet (z. B. Touristinnen und Touristen, EU-Store-Verfügbarkeit, Art. 3 Abs. 2 DSGVO). Wir erfüllen sie vorsorglich vollständig.
- **App Stores:** Apple Privacy Nutrition Label + Privacy Manifest (`PrivacyInfo.xcprivacy`), Google Play Data Safety
- **Datenquelle:** Nutzungsbedingungen von opentransportdata.swiss (Attribution, Rate-Limits)

### 6.2 Grundsatz: Datenminimierung (Privacy by Design & by Default, Art. 7 DSG / Art. 25 DSGVO)

| Daten | Wo | Zweck | Übermittlung |
|---|---|---|---|
| Favoriten, Routinen, Einstellungen | nur lokal (Drift/SQLite) | Kernfunktion | keine |
| Suchverlauf | nur lokal, max. 20 Einträge, löschbar | Komfort | keine |
| Standort | nur flüchtig im Speicher | „In der Nähe“ | gerundete Koordinaten (≈ 100 m) an die API für die Haltestellensuche |
| Haltestellen-IDs, Suchbegriffe | – | API-Abfrage | an opentransportdata.swiss bzw. später den eigenen Proxy |
| IP-Adresse | – | technisch nötig für HTTP | an opentransportdata.swiss bzw. später den Proxy (der sie nicht loggt) |
| Notification-Berechtigung | OS | Routinen-Hinweise | keine (lokale Notifications) |

**Nicht erhoben:** Konten, E-Mail, Geräte-IDs, Werbe-IDs, Analytics, Crash-Reports, Bewegungsprofile.

### 6.3 Umsetzung

- **Keine Drittanbieter-SDKs** mit Datenabfluss (CI-Check gegen eine Deny-List: Firebase, Google Analytics, Facebook SDK, …)
- **Fonts, Bilder, Animationen** werden gebündelt, nicht zur Laufzeit von CDNs geladen
- **Standort:** Einwilligung erst beim Tippen auf „In der Nähe“ (Just-in-time), nur „Beim Verwenden der App“, Koordinaten werden vor dem Senden gerundet
- **Transportverschlüsselung:** nur HTTPS (TLS 1.2+), iOS ATS strikt, Android `network_security_config` ohne Cleartext
- **Lokale Daten:** in der App-Sandbox. Kein Backup sensibler Daten nötig, da keine sensiblen Daten vorliegen (Routinen könnten Rückschlüsse auf Wohn-/Arbeitsort zulassen → von Cloud-Backups ausnehmen bzw. dokumentieren)
- **Betroffenenrechte** (Auskunft, Löschung, Datenportabilität): direkt in der App unter „Meine Daten“ – Ansicht, JSON-Export, „Alles löschen“
- **Logs:** nur lokal, ohne personenbezogene Inhalte, Rotation nach 7 Tagen, nicht übertragen

### 6.4 Dokumente vor dem Release

- [ ] Datenschutzerklärung DE/FR/IT/EN (Informationspflicht Art. 19 DSG / Art. 13 DSGVO): Verantwortliche Stelle, Daten, Zwecke, Empfänger (opentransportdata.swiss bzw. Proxy-Hoster), Auslandsbekanntgabe, Rechte, Kontakt
- [ ] Impressum
- [ ] Apple Privacy Manifest + Nutrition Label („Data Not Collected“, sofern die Prüfung das bestätigt)
- [ ] Google Play Data Safety
- [ ] Attribution der Datenquelle
- [ ] Bei Einführung des Proxys: Auftragsverarbeitungsvertrag (AVV/DPA) mit dem Hoster, Hosting-Region CH/EU, Datenschutzerklärung anpassen
- [ ] Bei Einführung eines Backends mit Push: Datenschutz-Folgenabschätzung prüfen, Push-Tokens als Personendaten behandeln

### 6.5 Sicherheit

- Abhängigkeits-Scans (Dependabot/Renovate, `osv-scanner`)
- Secrets nie im Repo (`gitleaks` in der CI)
- Code-Obfuskation (`--obfuscate --split-debug-info`) für Release-Builds
- Signierte Releases, reproduzierbare Builds wo möglich

---

## 7. Qualität & Tests

### 7.1 Teststrategie (Testpyramide)

| Ebene | Werkzeug | Fokus | Ziel |
|---|---|---|---|
| **Unit** | `flutter_test`, `mocktail` | Domain-Logik, Use Cases, Parser (OJP/SIRI-XML), Routinen-Entscheidungen, Deduplizierung, Zeit-/Zeitzonenlogik | ≥ 95 % Zeilenabdeckung in `domain/` und `ojp_client`, ≥ 85 % gesamt |
| **Widget** | `flutter_test` | Komponenten und Screens in allen Zuständen (laden, leer, Fehler, offline, Daten) | Jeder Screen in jedem Zustand |
| **Golden** | `alchemist` | Pixelvergleich: hell/dunkel × DE/FR/IT/EN × Schriftgrössen 100 %/200 % | Alle Komponenten und Screens |
| **Integration/E2E** | `patrol` | Komplette Flows auf Emulator/Simulator inkl. Berechtigungsdialogen und Notifications | Alle MVP-User-Journeys |
| **Native Widgets** | XCTest + Snapshot-Tests (Swift), JUnit + Glance-Tests/Robolectric (Kotlin) | Snapshot-Parsing, Timeline-Generierung, Rendering pro Grösse | Alle Widget-Typen und Grössen |
| **Contract** | JSON-Schema-Tests in Dart/Swift/Kotlin | Widget-Snapshot-Format bleibt kompatibel | 100 % der Felder |
| **API-Fixtures** | Aufgezeichnete echte OJP/SIRI-Antworten (anonymisiert) | Parser gegen Realität, inkl. Sonderfälle (Ausfall, Gleiswechsel, Mitternacht, Zeitumstellung) | Fixture-Bibliothek wächst mit jedem Bug |
| **A11y** | `flutter_test` Accessibility Guidelines (`meetsGuideline`), manuelle Checks mit VoiceOver/TalkBack | Kontrast, Tap-Ziele ≥ 48 dp, Semantik-Labels | Alle Screens |

### 7.2 Spezielle Testfälle (Auszug)

- Abfahrt kurz vor/nach Mitternacht, Betriebstag-Wechsel
- Sommer-/Winterzeitumstellung während eines Routine-Zeitfensters
- Verspätung genau auf dem Schwellwert
- Doppelte Störungsmeldungen mit leicht geänderter Version → nur eine Notification
- API liefert 429 / Timeout / ungültiges XML
- Leere Haltestelle (keine Abfahrten in der nächsten Stunde) vs. Fehler
- Sehr lange Haltestellen-/Zielnamen (z. B. „Zürich Flughafen, Fracht“) in allen Widget-Grössen
- Rätoromanische/französische Sonderzeichen in Namen

### 7.3 Qualitätsregeln

- **Lint:** `very_good_analysis` (strikt), `dart format` in der CI
- **Coverage-Gate:** PR schlägt fehl, wenn die Abdeckung unter die Ziele fällt
- **Golden-Updates** nur bewusst und mit Review
- **Definition of Done:** Tests geschrieben, Golden aktualisiert, alle 4 Sprachen übersetzt, A11y geprüft, Dark Mode geprüft, Changelog-Eintrag
- **Architektur-Tests:** Import-Regeln (z. B. `domain/` importiert nie `flutter` oder `data/`), geprüft mit einem Custom-Lint/`import_lint`
- **Konventionelle Commits** + automatischer Changelog

### 7.4 CI/CD (GitHub Actions)

```
on PR:
  ├── analyze + format
  ├── unit + widget tests + coverage gate
  ├── golden tests (Linux, festgelegte Fonts)
  ├── ojp_client package tests
  ├── iOS widget tests (macOS runner)
  ├── Android widget tests
  ├── gitleaks + osv-scanner + Lizenz-Check (GPL-kompatibel) + SDK-Deny-List
  └── build debug (iOS + Android)

nightly / pre-release:
  └── patrol E2E auf Emulator + Simulator

on tag:
  └── signierte Release-Builds → TestFlight / Play Internal Testing (z. B. via fastlane)
```

---

## 8. Internationalisierung & Barrierefreiheit

- ARB-Dateien für DE (Quelle), FR, IT, EN; Pluralformen und Geschlechtsneutralität beachten
- Haltestellennamen **nie** übersetzen (offizielle Namen aus den Daten)
- Zeit-/Datumsformate gemäss `de_CH`, `fr_CH`, `it_CH`, `en_GB`
- Fehlende Übersetzungen lassen den CI-Build fehlschlagen
- Screenreader: Abfahrtszeile als eine semantische Einheit, z. B. „Tram 9 nach Hirzenbach, in 3 Minuten, 2 Minuten verspätet, Kante B“
- Farbe nie als einziger Informationsträger (Verspätung zusätzlich mit Icon und Text)
- Dynamische Schrift bis 200 % ohne abgeschnittene Inhalte
- „Bewegung reduzieren“ deaktiviert alle dekorativen Animationen

---

## 9. Roadmap

| Phase | Inhalt | Ergebnis |
|---|---|---|
| **0 – Fundament** | Repo-Setup, CI, Lints, Design-Tokens, `ojp_client`-Paket mit Fixtures, Architektur-Gerüst, l10n-Gerüst | Grüne Pipeline, leere App mit Theme |
| **1 – Abfahrten** | Haltestellensuche, Abfahrtstafel, Favoriten, Offline-Cache | Benutzbare App ohne Widgets |
| **2 – Design-Politur** | Illustrationen, Rive-Piktogramme, Mikroanimationen, Onboarding, Dark Mode, Golden Tests | „Schöne“ App |
| **3 – Widgets** | Snapshot-Format, iOS WidgetKit + Android Glance (Abfahrten, Sperrbildschirm) | Widgets auf beiden Plattformen |
| **4 – Störungen & Routinen** | SIRI-SX, Routinen, Hintergrundprüfung, lokale Notifications, Pendel- und Störungs-Widget | MVP komplett |
| **5 – Release** | Datenschutzerklärung, Impressum, Store-Einträge, Privacy Labels, Beta über TestFlight/Play Testing | v1.0 |
| **v1.x** | Mini-Proxy (Key-Schutz + Caching), Verbindungssuche, Live Activities, Trinkgeld-IAP | |
| **v2 (optional)** | Schlankes Backend für echte Push-Benachrichtigungen bei Störungen (anonyme Push-Tokens, Hosting CH/EU) | Zuverlässige Echtzeit-Alarme |

---

## 10. Risiken

| Risiko | Auswirkung | Massnahme |
|---|---|---|
| API-Key wird aus der App extrahiert | Kontingent missbraucht, Key gesperrt | Separate Keys, schnelle Rotation, Proxy in v1.x priorisieren |
| Rate-Limits bei vielen Nutzenden | Ausfälle | Aggressives Caching, Proxy mit geteiltem Cache |
| Hintergrundausführung unzuverlässig (v. a. iOS) | Verpasste Hinweise | Transparenz in der App, Zeitfenster-Planung, langfristig Backend-Push |
| Widget-Refresh-Budget | Veraltete Daten im Widget | Timeline/Chronometer, „Stand“-Zeitstempel, interaktiver Refresh-Button |
| OJP-Komplexität (XML, Sonderfälle) | Parserfehler | Eigenes Paket, Fixture-basierte Tests, Fuzzing der Parser |
| Verwechslung mit offiziellen Apps / Markenrecht | Store-Ablehnung, Abmahnung | Keine SBB-Logos/-Farben als Branding, eigener Name/Stil, klarer Hinweis „inoffiziell“ |
| GPL-Lizenz und App Store | Mögliche Konflikte mit App-Store-Bedingungen | Vor dem Release prüfen (ggf. Zusatzerlaubnis nach GPL §7 für Store-Vertrieb, da du Rechteinhaber bist) |

---

## 11. Offene Punkte

- [ ] Finaler Name und Markenprüfung „Övi“ (Store-Verfügbarkeit, Marken-Datenbank IGE/Swissreg)
- [ ] Maskottchen: ja/nein, Stil
- [ ] Primärfarbe und Font final festlegen
- [ ] Aktuelle Rate-Limits und Nutzungsbedingungen von opentransportdata.swiss prüfen und dokumentieren
- [ ] Verantwortliche Stelle für Impressum und Datenschutzerklärung (Privatperson oder Firma)
- [ ] Vorgehen GPL ↔ App Store klären
