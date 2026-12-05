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
| Framework | Flutter (Dart), Homescreen-Widgets nativ (SwiftUI/WidgetKit, Kotlin/`RemoteViews`, siehe ADR 0010) |
| Architektur | Feature-First Clean Architecture mit Riverpod |
| Datenquelle | [opentransportdata.swiss](https://opentransportdata.swiss) (OJP 2.0 für Haltestellen/Abfahrten, SIRI-SX für Störungen) |
| Backend | Kleiner Övi-Server als Proxy (Dart, Docker, Dokploy auf einem VPS in der Schweiz), siehe ADR 0012 |
| API-Key | Nur auf dem Övi-Server, nicht in der App (ADR 0012) |
| Benachrichtigungen | Lokal, auf Basis von Pendel-Routinen (Zeitfenster) |
| Sprachen | DE, FR, IT, EN |
| Design | Modern, verspielt & lebendig: Swiss-Pastell-Illustrationen, Maskottchen „Övi“, animierte Szenen (Tageszeit, Wetter, Saison), animierte Piktogramme, Haptik statt Ton |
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
- Umgesetzt mit den Meldungen aus den Abfahrtsantworten (ADR 0009); schweizweit über SIRI-SX siehe [TODO.md](TODO.md)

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

- Umgesetzt (ADR 0011): Speichern direkt aus der Tafel samt Richtung, Statuskarte auf „Heute“, „Heute nicht“, Prüfung alle ~5 min im Fenster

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
- **Android:** `RemoteViews` (statt Jetpack Glance, ADR 0010), Konfigurations-Activity für die Haltestelle
- Countdowns laufen ohne Netz weiter (Timeline-Einträge bzw. Chronometer)
- Klare Anzeige „Stand: 07:12“, damit veraltete Daten erkennbar sind

#### F) Einstellungen & Rechtliches

- Sprache (System/DE/FR/IT/EN), Theme (System/Hell/Dunkel), **Akzentfarbe** (6 Farben + Systemfarben auf Android), Animationen (System/reduziert), Haptik, Wetter im Header
- Verspätungsschwellwert, Ruhezeiten
- „Meine Daten“: Übersicht aller lokal gespeicherten Daten, Export (JSON), **alles löschen**
- Datenschutzerklärung, Impressum, Open-Source-Lizenzen, Datenquellen-Attribution

### 3.2 Bewusst nicht im MVP

- Verbindungssuche A → B (v1.x, über OJP `TripRequest`) ✅ ADR 0013
- Tickets/Billette
- Konten, Synchronisation
- Live Activities / laufende Fahrt (v1.x)
- Server-Push

---

## 4. Design

### 4.1 Designsprache: „Freundlich unterwegs“

- **Basis:** Material 3 mit eigenem Theme, auf iOS an die Plattformkonventionen angepasst (Navigation, Haptik, Scroll-Physik)
- **Farbe:** Standard-Akzent **Petrol `#0E7C86`** mit Aprikose `#FFA374` als Zierfarbe. Die Akzentfarbe ist **vom Nutzer wählbar** (siehe §4.3). Linienfarben stammen aus den Daten. Alle Kombinationen werden auf Kontrast ≥ 4.5:1 (Text) bzw. ≥ 3:1 (Grafik) geprüft
- **Formen:** weiche Radien (16–24 dp), „Ticket“-artige Karten mit Perforationsdetail als Wiedererkennungsmerkmal
- **Typografie:** **Nunito** (rund, freundlich) für Titel, Header und grosse Countdowns, **Inter** für Text und alle Zeiten (tabellarische Ziffern `tnum`). Beide SIL OFL, lokal gebündelt, keine Abrufe zur Laufzeit
- **Dark Mode:** von Anfang an vollwertig, nicht nur invertiert

### 4.2 Lebendigkeit: Die App „lebt“

Övi soll sich anfühlen wie eine kleine, lebendige Schweizer Welt: Es ist Morgen oder Nacht, es schneit oder die Sonne scheint, Trams rollen durchs Bild, und das Maskottchen reagiert auf das, was gerade im ÖV passiert. Lebendigkeit ist dabei **Information**, keine Dekoration: Jede Animation erzählt etwas (Tageszeit, Wetter, Pünktlichkeit, Erfolg, Ladezustand).

#### 4.2.1 Illustrationsstil: „Swiss-Pastell“

- **Flach & rund:** geometrische Grundformen, grosszügige Rundungen, keine harten Outlines, leichte Schatten nur als Farbflächen
- **Palette:** warme Pastelltöne (Himmelblau, Seegrün, Apricot, Sand, Altrosa) mit einem kräftigen Petrol als Anker. Für den Dark Mode existiert eine abgestimmte **Nacht-Palette** (gedämpfte Blau-Violett-Töne, warmes Fensterlicht), keine simple Invertierung
- **Schweizer Motive:** Bergsilhouetten, Seen mit Dampfschiff, Altstadt-Dächer, Viadukte, Seilbahnen, Kuhglocken, Jura, Tessiner Palmen. Regionale Varianten möglich (Deutschschweiz, Romandie, Tessin, Alpen)
- **Keine** offiziellen Logos, Fahrzeugdesigns oder Farben von Transportunternehmen (Markenrecht), sondern stilisierte, eigene Fahrzeuge
- **Technik:** Vektor-basiert (Rive für alles Animierte, SVG für Statisches), Farben als Tokens, damit Hell/Dunkel/Saison per Laufzeit umgefärbt werden können

#### 4.2.2 Maskottchen „Övi“

Ein kleines, rundliches Tram mit grossen Fenster-Augen, Stromabnehmer als „Antenne“ und roten Bäckchen. Umgesetzt als **Rive-State-Machine**, damit Övi live auf Zustände reagiert:

| Zustand | Auslöser | Animation |
|---|---|---|
| `idle` | Standard | blinzelt, wippt leicht, Stromabnehmer funkt ab und zu |
| `happy` | alle Routinen pünktlich | hüpft, Augen als Halbmonde, kleine Herzchen |
| `worried` | Verspätung ≥ Schwelle | Schweisstropfen, schaut auf eine Uhr |
| `sad` | Ausfall/Störung | Augen nach unten, kleine Regenwolke über dem Kopf |
| `sleeping` | Nachtruhe (ca. 00:30–05:00) bzw. keine Abfahrten | Augen zu, „Zzz“, Nachtmütze |
| `searching` | Suche/Laden | Fernglas, dreht sich hin und her |
| `offline` | kein Netz | hält ein Schild „Funkloch“, Antenne hängt |
| `celebrating` | Erfolgs-Momente | Konfetti, dreht eine Pirouette |
| `seasonal` | Saison/Feiertag | trägt Mütze/Schal, Sonnenbrille, Schweizerfähnchen, Lichterkette |

Övi erscheint im Onboarding, in Leerzuständen, im Header des Heute-Tabs (klein) und bei Erfolgen, aber **nie** im Weg wichtiger Informationen.

#### 4.2.3 Lebendiger Header („Övi-Welt“)

Der Kopfbereich des Heute-Tabs ist eine kleine, animierte Szene in mehreren Ebenen (Parallax beim Scrollen):

```
Ebene 4  Himmel        → Tageszeit-Verlauf, Sonne/Mond/Sterne, Wetter-Partikel
Ebene 3  Berge          → Silhouette, im Winter verschneit, Alpenglühen am Abend
Ebene 2  Stadt/See      → Häuser mit Fenstern, die nachts warm leuchten, Dampfschiff
Ebene 1  Gleis          → Övi bzw. Fahrzeuge der Favoriten fahren vorbei
```

**Tageszeit** (aus der lokalen Uhr, ohne Daten):

| Phase | Darstellung |
|---|---|
| Morgendämmerung | rosa-oranger Himmel, Sonne geht auf, erste Lichter gehen aus |
| Tag | blauer Himmel, Wolken ziehen langsam |
| Abend | Alpenglühen, lange Schatten, Fenster gehen an |
| Nacht | Sternenhimmel mit gelegentlicher Sternschnuppe, Mond, Övi schläft |

**Wetter** (animierte Partikel): Sonne mit Strahlen, Wolken, Regen (Tropfen + Pfützen-Ringe), Schnee (Flocken + weisse Dächer), Nebel (wandernde Schwaden, typisch Mittelland), Gewitter (Blitz, sehr dezent), Föhn (Wolkenwalze über den Bergen).

**Jahreszeiten & Feiertage:**

| Anlass | Dekoration |
|---|---|
| Frühling | Blüten an Bäumen, Schmetterlinge |
| Sommer | sattes Grün, Badende im See, Övi mit Sonnenbrille |
| Herbst | buntes Laub, das über das Gleis weht |
| Winter | Schnee, Skifahrende am Berg, Övi mit Schal |
| Advent/Weihnachten | Lichterketten an den Häusern, Övi mit Weihnachtsmütze |
| Silvester/Neujahr | Feuerwerk um Mitternacht |
| 1. August | Schweizerfahnen, Höhenfeuer auf den Bergen, Feuerwerk |
| Fasnacht | Konfetti, Övi mit Larve |
| Ostern | versteckte Eier in der Szene (kleines Easter Egg zum Antippen 🥚) |

Saisonale Assets werden mit der App ausgeliefert (kein Nachladen von Servern), Datum aus der lokalen Uhr, regionale Feiertage optional nach Kanton der Favoriten.

#### 4.2.4 Animierte Verkehrsmittel-Piktogramme

Eigene, runde Piktogramme für **Zug, S-Bahn, Tram, Bus, Postauto-artiger Überlandbus (ohne Marke), Schiff, Standseilbahn, Luftseilbahn, Zahnradbahn, Metro, Ruftaxi**. Jedes Piktogramm ist eine kleine Rive-State-Machine:

| Zustand | Animation |
|---|---|
| `idle` | statisch (Standard in Listen, schont Akku) |
| `arriving` (< 2 min) | Fahrzeug fährt von links ein, Scheinwerfer blinken |
| `departing` (jetzt) | Fahrzeug fährt rechts aus dem Bild, Staubwölkchen |
| `delayed` | kleine Uhr pendelt, Piktogramm in Warnfarbe |
| `cancelled` | Fahrzeug hält, durchgestrichen mit sanftem „Wackeln“ |
| `loading` | Räder drehen sich, Schiff schaukelt, Gondel schwingt |

Zusätzlich typische Details: Tram-Stromabnehmer funkt, Bus-Blinker, Schiff mit Rauchwölkchen, Seilbahn-Gondel schwingt am Seil.

#### 4.2.5 Funktionsspezifische Animationen & Bilder

| Feature / Moment | Animation bzw. Bild |
|---|---|
| **Splash / App-Start** | Övi fährt ins Bild, hält an, Türen öffnen sich → App erscheint (≤ 800 ms, überspringbar durch Bereitschaft) |
| **Onboarding** | 3 illustrierte Szenen: Övi winkt am Bahnhof → Övi setzt eine Stecknadel auf eine Haltestelle → Övi läutet eine kleine Glocke (Benachrichtigungen) |
| **Pull-to-Refresh** | Ein Tram fährt beim Ziehen über ein Gleis, beim Loslassen fährt es los. Am Ende ein kleiner „Ding-Ding“-Haptik-Impuls |
| **Abfahrtstafel** | Fallblatt-Animation (Split-Flap) bei Zeit- und Gleisänderungen, Countdown-Ziffern rollen. Gleisänderung blinkt kurz gelb |
| **„Fährt jetzt ab“** | Zeile pulsiert sanft, Piktogramm fährt aus dem Bild, Zeile gleitet nach oben weg |
| **Annäherungs-Balken** | Mini-Strecke unter der nächsten Abfahrt: Fahrzeug-Punkt bewegt sich (zeitbasiert interpoliert) auf die Haltestelle zu |
| **Haltestellensuche** | Övi mit Fernglas während der Suche, Treffer gleiten gestaffelt ein (Stagger) |
| **„In der Nähe“** | Radar-Wellen um einen Pin, Haltestellen „ploppen“ auf |
| **Favorit hinzufügen** | Herz/Stern füllt sich mit Farbe, kleines Konfetti, Karte fliegt in die Favoritenliste |
| **Favoriten sortieren** | Karten heben sich beim Drag an (Schatten + Skalierung), andere weichen weich aus |
| **Routine anlegen** | Kalender-Illustration, Wochentage „stempeln“ sich ab, am Ende fährt Övi in den Sonnenaufgang → Konfetti |
| **Routine-Status** | Ampel-Kreis mit animiertem Füllstand bis zur Abfahrt. Grün atmet ruhig, Gelb pulsiert, Rot wackelt kurz |
| **Störungen: alles ok** | Sonnige Szene, Övi fährt fröhlich über ein Viadukt |
| **Störung aktiv** | Baustellen-Szene: Absperrgitter, Bagger, Övi wartet geduldig. Je nach Ursache eigene Illustrationen: Baustelle, Unwetter, technische Störung (Werkzeugkasten), Unfall (neutral, ohne Drastik), Grossanlass (Festzelt) |
| **Störung behoben** | Absperrung wird weggeräumt, Övi fährt weiter, grüner Haken |
| **Offline** | Schnecke mit Funkmast kriecht übers Gleis, Övi mit „Funkloch“-Schild |
| **Fehler** | Övi hat sich „verfahren“ und hält eine Karte verkehrt herum, mit „Nochmals versuchen“-Button |
| **Leere Abfahrtstafel** | Nachtszene, Övi schläft im Depot: „Heute fährt hier nichts mehr“ |
| **Benachrichtigungs-Erlaubnis** | Övi mit Glocke, die sanft schwingt |
| **Pünktlichkeits-Streak** | Abzeichen-Sammlung (rein lokal): „5 Tage pünktlich“, „Frühaufsteher“ (Abfahrt vor 6 Uhr), „Nachteule“, „Seebär“ (Schifffahrt), „Bergfex“ (Seilbahn). Freischalten mit Abzeichen-Animation |
| **Tab-Leiste** | Icons animieren beim Antippen (Haus öffnet Tür, Lupe zoomt, Warndreieck wackelt, Zahnrad dreht) |
| **Theme-Wechsel** | Sonne „geht unter“ und der Mond auf, Farben blenden weich über |
| **Einstellungen „Alles löschen“** | Övi kehrt mit Besen das Gleis sauber, danach frischer Start |
| **App-Icon** | Övi-Gesicht. Optional saisonale alternative Icons zur manuellen Auswahl |

**Seitenübergänge:** Shared-Element-Transitions (Favoritenkarte → Abfahrtstafel), Container-Transform von Material 3, auf iOS native Swipe-Back-Geste.

#### 4.2.6 Widgets: lebendig im Rahmen der Systemgrenzen

Homescreen-Widgets dürfen auf beiden Plattformen kaum frei animieren. Övi holt das Maximum heraus:
- **iOS:** `contentTransition(.numericText())` für rollende Ziffern, animierte Übergänge zwischen Timeline-Einträgen, interaktive Buttons (iOS 17) mit Übergangsanimation
- **Android:** Chronometer-Countdown, sanfte Layout-Übergänge beim Aktualisieren
- **Statische, aber lebendige Bilder:** Widget-Hintergrund passt sich Tageszeit, Wetter und Saison an (kleine Szene im Swiss-Pastell-Stil), Övi zeigt im kleinen Widget seinen Stimmungszustand (happy/worried/sad/sleeping) als Bild

#### 4.2.7 Haptik statt Ton

Övi spielt **keine Töne** ab (Benachrichtigungen nutzen den Systemton). Stattdessen gezieltes haptisches Feedback:

| Aktion | Haptik |
|---|---|
| Favorit, Abzeichen, Routine gespeichert | `success` |
| Pull-to-Refresh ausgelöst | `light impact` |
| Drag & Drop anheben/ablegen | `selection` |
| Verspätung/Ausfall in offener Tafel neu erkannt | `warning` |

Haptik ist in den Einstellungen abschaltbar und respektiert die Systemeinstellungen.

#### 4.2.8 Regeln für Bewegung

- **Dauer:** Mikroanimationen 150–300 ms, Übergänge 300–500 ms, Feier-Momente ≤ 1.5 s. Nichts blockiert die Bedienung
- **Easing:** einheitliche Kurven aus den Design-Tokens (`emphasized`, `standard`, `bounce` für verspielte Momente)
- **Reduzierte Bewegung** (System oder App-Einstellung): Szenen werden statisch dargestellt (passendes Standbild zur Tageszeit/Saison), Übergänge werden zu Überblendungen, Konfetti entfällt. Die Information (Ampelfarbe, Icons, Texte) bleibt vollständig erhalten
- **Akku & Leistung:** Animationen laufen nur, solange sie sichtbar sind (`VisibilityDetector`/`TickerMode`). Im Energiesparmodus wird die Header-Szene pausiert. Partikelanzahl begrenzt. Ziel: 60/120 fps ohne Jank auf einem Mittelklasse-Android (z. B. Galaxy A-Serie)
- **Budget:** alle Animations- und Illustrations-Assets zusammen ≤ 6 MB im App-Bundle
- **Keine Ablenkung:** In Listen sind Piktogramme standardmässig statisch, animiert wird nur die *nächste* relevante Abfahrt
- **Keine Endlosschleifen in Sichtfeld-Mitte:** dauerhafte Bewegung nur im Header (WCAG 2.2.2: über 5 s laufende Bewegung ist pausierbar → Tippen auf den Header pausiert die Szene)

#### 4.2.9 Technische Umsetzung der Animationen

| Baustein | Technik |
|---|---|
| Maskottchen, Piktogramme, Szenen-Ebenen | **Rive** (State Machines, Inputs aus Riverpod-State: `mood`, `timeOfDay`, `weather`, `season`) |
| Einfache Mikroanimationen | Flutter `implicit animations` und `flutter_animate` |
| Fallblatt-/Rollziffern | eigene Komponente `FlipDigit` (CustomPainter + `AnimationController`) |
| Partikel (Schnee, Regen, Konfetti) | eigener leichter Partikel-Painter mit fester Obergrenze |
| Seitenübergänge | `animations`-Paket (Container Transform), Hero-Animationen |
| Haptik | `HapticFeedback` (Flutter) |
| Szenen-Logik | reine Dart-Funktion `SceneResolver(clock, weather?, region?) → SceneState` (testbar) |

Die Szenen-Logik ist von der Darstellung getrennt: `SceneResolver` und `MascotMoodResolver` sind reine Funktionen in `domain/` und werden umfassend getestet (Grenzfälle wie Sonnenaufgang, Mitternacht, Feiertag + Schnee).

#### 4.2.10 Wetter-Datenquelle

- **Quelle:** Open-Meteo (kein Key, CC BY 4.0, für die Schweiz mit MeteoSchweiz-Modellen); MeteoSchweiz OGD geprüft, aber für eine App zu schwer (ADR 0008)
- **Datenschutz:** abgefragt für die **Koordinaten der ersten Favoriten-Haltestelle**, nicht für den GPS-Standort, auf ~1 km gerundet. Kein Wetter, wenn keine Favoriten bestehen (dann Wetter nach Jahreszeit)
- **Häufigkeit:** max. stündlich, gecacht, ohne Netz bis 6 h alter Stand
- **Abschaltbar:** „Wetter im Header“ in den Einstellungen deaktivierbar → keine Wetter-Abfragen
- Wetter ist **nur Stimmung**, keine Wettervorhersage-Funktion

### 4.3 Wählbare Akzentfarbe

| Akzent | Seed | Övi-Farbe |
|---|---|---|
| Petrol (Standard) | `#0E7C86` | Petrol mit Aprikosen-Streifen |
| Seeblau | `#2F7FD3` | Blau mit gelbem Streifen |
| Alpenglühen | `#D35A87` | Himbeer mit hellgelbem Streifen |
| Wiese | `#3E9B5C` | Grün mit Aprikosen-Streifen |
| Lavendel | `#7B61C9` | Violett mit gelbem Streifen |
| Aprikose | `#E07A3F` | Aprikose mit Petrol-Streifen |
| Systemfarben (Android 12+) | Material You | Övi nimmt die System-Primärfarbe an |

- UI-Farben werden mit `ColorScheme.fromSeed` aus dem Seed erzeugt (hell und dunkel), damit jeder Akzent kontrastsicher ist
- Status-Farben (pünktlich/verspätet/Ausfall/Info) sind **fix** und hängen nicht vom Akzent ab
- Övi wird in Rive über Farb-Inputs umgefärbt, die statischen SVGs gibt es pro Akzent (`design/assets/mascot/accents/`)
- Der Wechsel wird animiert (Farben blenden weich über, Övi hüpft kurz)
- Die Widgets übernehmen den Akzent über den geteilten Speicher
- Einstellung unter *Mehr → Darstellung*, zusätzlich im Onboarding als verspielte Auswahl („Welche Farbe hat dein Övi?“)

Alle Werte stehen in `design/tokens.json`. Eine animierte Vorschau liegt in `design/preview.html`.

### 4.4 Assets & Bildquellen

- **Basis-Assets als SVG** (Maskottchen in 5 Stimmungen und 6 Akzentfarben, 9 Verkehrsmittel-Piktogramme, Header-Szenen Tag/Nacht/Winter, 3 Leerzustände, App-Icon) werden per Skript aus den Tokens erzeugt: `design/tools/generate_svgs.py`
- Die SVG-Gruppen haben sprechende IDs und werden als Ebenen in **Rive** importiert und dort animiert
- **Aufwändigere Illustrationen** (Onboarding, Störungsursachen, Saisons, Abzeichen, Store-Grafiken) entstehen mit KI (bevorzugt Recraft, da Vektor-Ausgabe) oder durch eine Illustratorin bzw. einen Illustrator, siehe `design/KI_PROMPTS.md`
- Herkunft und Lizenz jedes Assets werden in `design/assets/SOURCES.md` dokumentiert

### 4.5 Informationsarchitektur

```
Tab-Leiste
├── 🏠 Heute        – Routinen-Status, Favoriten-Karten mit nächsten Abfahrten, Störungsbanner
├── 🔍 Suchen       – Haltestellensuche, In der Nähe, Verlauf
├── ⚠️ Störungen    – Meine Störungen / Alle in meinen Regionen
└── ⚙️ Mehr         – Routinen, Einstellungen, Meine Daten, Rechtliches
```

Onboarding (3 Screens, überspringbar): Willkommen → erste Favorit-Haltestelle wählen → optional Benachrichtigungen erlauben (mit Erklärung *warum*, erst wenn eine Routine angelegt wird).

### 4.6 Design-Deliverables

1. Moodboard „Swiss-Pastell“ + Farb-/Typo-/Motion-Tokens (Dauer, Easing)
2. Charakterblatt Maskottchen „Övi“ (Ansichten, Ausdrücke, saisonale Accessoires)
3. Figma-Komponentenbibliothek (Karten, Abfahrtszeile, Badges, Leerzustände)
4. Screens für alle MVP-Flows, hell/dunkel, inkl. grösste Schriftgrösse
5. Widget-Mockups pro Grösse und Plattform, inkl. Tageszeit-/Saison-Hintergründe
6. Rive-Dateien: Maskottchen-State-Machine, Verkehrsmittel-Piktogramme, Header-Szene (4 Ebenen), Tab-Icons
7. Illustrationsset: Leerzustände, Fehler, Offline, Störungsursachen, Onboarding, Abzeichen
8. Motion-Spezifikation (Video/Prototyp) für alle Animationen aus §4.2.5 inkl. Reduced-Motion-Varianten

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
        │ iOS WidgetKit  │               │ Android Widgets  │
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
android/app/src/main/.../widget/  # Widgets mit RemoteViews (Kotlin)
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
| Widgets-Bridge | eigener Kanal `ch.oevi/widgets` (ADR 0010) |
| Hintergrund | `workmanager` (Android) bzw. `BGTaskScheduler` über Platform Channel (iOS) |
| Notifications | `flutter_local_notifications` |
| Standort | eigener Plattformkanal ohne Google Play Services (nur „while in use“, siehe ADR 0007) |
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
| Wetter | lokal gecacht (30 min) | Stimmung im Header | auf ~1 km gerundete Koordinaten der Favoriten-Haltestellen an MeteoSchweiz/Open-Meteo, abschaltbar |
| Abzeichen/Streaks | nur lokal | Spass/Motivation | keine |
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
| **Animation** | `flutter_test` (fake async), Rive-Tests, Golden-Frames | `SceneResolver`/`MascotMoodResolver` (alle Tageszeiten, Wetter, Saisons, Feiertage), Zustandswechsel der State Machines, Reduced-Motion-Varianten, Animationen stoppen bei Unsichtbarkeit | 100 % der Resolver, jede Animation mit Golden für Start-/Endbild |
| **Performance** | `integration_test` + `flutter drive --profile`, Timeline-Auswertung | Frame-Zeiten von Header-Szene, Abfahrtstafel und Pull-to-Refresh | keine Frames > 16 ms im Profilbuild auf Referenzgerät, Asset-Budget ≤ 6 MB in der CI geprüft |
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
| **0 – Fundament** ✅ | Repo-Setup, CI, Lints, Design-Tokens, `ojp_client`-Paket mit Fixtures, Architektur-Gerüst, l10n-Gerüst | Grüne Pipeline, leere App mit Theme |
| **1 – Abfahrten** ✅ | Haltestellensuche, Abfahrtstafel, Favoriten, Offline-Cache | Benutzbare App ohne Widgets |
| **2 – Lebendigkeit** ✅ | Maskottchen Övi, Header-Szene (Tageszeit, Saison, Feiertage, Wetter), animierte Piktogramme, funktionsspezifische Animationen, Onboarding, Dark Mode, Haptik, Abzeichen, Golden- & Performance-Tests | Lebendige, schöne App |
| **3 – Widgets** ✅ | Snapshot-Format, iOS WidgetKit + Android RemoteViews (Abfahrten, Sperrbildschirm) | Widgets auf beiden Plattformen |
| **4 – Störungen & Routinen** ✅ | SIRI-SX, Routinen, Hintergrundprüfung, lokale Notifications, Pendel- und Störungs-Widget | MVP komplett |
| **5 – Release** | Datenschutzerklärung, Impressum, Store-Einträge, Privacy Labels, Beta über TestFlight/Play Testing | v1.0 |
| **v1.x** | Mini-Proxy (Key-Schutz + Caching) ✅ (ADR 0012), Verbindungssuche ✅ (ADR 0013), Live Activities, Trinkgeld-IAP | |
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
| Animationen kosten Akku/Leistung oder lenken ab | Schlechte Bewertungen, A11y-Probleme | Sichtbarkeits-gesteuerte Animationen, Energiesparmodus, Performance-Tests, Reduced Motion, Header pausierbar |
| Aufwand für Illustrationen/Animationen unterschätzt | Verzögerung | Stufenweise: zuerst Maskottchen + Piktogramme + Tageszeit, Saisons/Feiertage danach |
| Verwechslung mit offiziellen Apps / Markenrecht | Store-Ablehnung, Abmahnung | Keine SBB-Logos/-Farben als Branding, eigener Name/Stil, klarer Hinweis „inoffiziell“ |
| GPL-Lizenz und App Store | Mögliche Konflikte mit App-Store-Bedingungen | Vor dem Release prüfen (ggf. Zusatzerlaubnis nach GPL §7 für Store-Vertrieb, da du Rechteinhaber bist) |

---

## 11. Offene Punkte

- [ ] Finaler Name und Markenprüfung „Övi“ (Store-Verfügbarkeit, Marken-Datenbank IGE/Swissreg)
- [x] Maskottchen: „Övi“, ein kleines Tram (siehe §4.2.2)
- [x] Illustrationsstil: Swiss-Pastell, flach & rund
- [x] Akzentfarben und Schriften festgelegt (Petrol als Standard, wählbar; Nunito + Inter)
- [ ] Wer erstellt Illustrationen und Rive-Animationen (selbst, Freelancer, Budget)?
- [x] Wetterquelle: Open-Meteo (ADR 0008)
- [x] Störungen schweizweit über SIRI-SX (Variante B): ungeplante Ereignisse ✅, geplante offen, siehe [TODO.md](TODO.md)
- [x] Rate-Limits von opentransportdata.swiss geprüft: 50/min, 20 000/Tag je Key (siehe docs/ENTWICKLUNG.md). Nutzungsbedingungen vor dem Release nochmals lesen.
- [ ] Verantwortliche Stelle für Impressum und Datenschutzerklärung (Privatperson oder Firma)
- [ ] Vorgehen GPL ↔ App Store klären
