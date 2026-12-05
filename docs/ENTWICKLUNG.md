# Entwicklung

## Voraussetzungen

- Flutter **3.50.1** (Dart 3.14). CI nutzt genau diese Version.
- Python 3 (Token- und SVG-Generatoren in `design/tools/`)
- Für Android: JDK 17 und das Android SDK. Für iOS: Xcode (iOS 17+).

## Erste Schritte

```bash
flutter pub get                 # erzeugt auch die Übersetzungen (lib/l10n/generated)
cp config/example.json config/dev.local.json   # API-Key eintragen (wird nie committet)
flutter run --dart-define-from-file=config/dev.local.json
```

Den API-Key gibt es kostenlos bei [opentransportdata.swiss](https://api-manager.opentransportdata.swiss).
Ohne Key läuft die App mit einem **Demo-Fahrplan**: erfundene, aber
plausible Haltestellen und Abfahrten (mit Verspätungen, Ausfällen,
Gleisänderungen; nachts fährt nichts). Ein Hinweis in Suche und Tafel macht
das sichtbar.

Für Veröffentlichungen läuft alles über den **Övi-Server**
(`server/`, ADR 0012): `flutter build apk --release
--dart-define=OEVI_SERVER=https://oevi.kurmann.dev` – dann steckt kein Key
im APK. In GitHub Actions wird das APK mit der Repository-Variable
`OEVI_SERVER` gebaut, sonst mit dem Secret `OJP_API_KEY` (Achtung: dann
lässt sich der Key aus dem APK-Artefakt auslesen).

## Projektaufbau

```
lib/
  app/              App-Widget, Router, Tab-Leiste
  core/             Querschnitt: Result/Failure, Konfiguration, Provider
  design_system/    Tokens (generiert), Theme, gemeinsame Widgets
  features/<name>/
    domain/         reines Dart: Modelle, Regeln, Schnittstellen
    data/           Implementierungen (Speicher, Netz)
    application/    Riverpod-Provider und Controller
    presentation/   Bildschirme und Widgets
  l10n/             ARB-Dateien (de ist die Vorlage) + generierter Code
packages/
  ojp_client/       reiner Dart-Client für OJP 2.0 (ohne Flutter)
design/             Tokens, SVG-Generatoren, Illustrationen, KI-Prompts
tool/               Hilfsskripte (Coverage-Gate)
```

Die Schichtenregeln werden in `test/architecture_test.dart` geprüft.

## Häufige Aufgaben

| Aufgabe | Befehl |
|---|---|
| Alle Tests | `flutter test` |
| Nur `ojp_client` | `cd packages/ojp_client && dart test` |
| Golden-Bilder aktualisieren | `flutter test --tags golden --update-goldens` |
| Coverage prüfen | `flutter test --coverage && dart run tool/coverage_gate.dart coverage/lcov.info 85 lib/core/=95 /domain/=95 /application/=95 /data/=95` |
| Screenshots (1080 × 2400) nach `docs/screenshots/` | `TZ=Europe/Zurich flutter test --tags screenshot --run-skipped --update-goldens` (die Zeitzone braucht es für die Tafeln mit aufgezeichneten Echtdaten) |
| GIFs der Övi-Welt (alle Szenen und Wetter) | `flutter test test/screenshots/drive_animation_test.dart --run-skipped --update-goldens && python3 tool/make_drive_gif.py` |
| APK bauen | `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` |
| Tokens neu erzeugen | `python3 design/tools/generate_tokens.py` (nach Änderung an `design/tokens.json`) |
| SVGs + Vorschau neu erzeugen | `python3 design/tools/generate_svgs.py && python3 design/tools/build_preview.py` |
| Neuer Text | in allen vier `lib/l10n/app_*.arb` eintragen, dann `flutter gen-l10n` |
| Kotlin-Tests der Widgets (JUnit + Robolectric) | `cd android && ./gradlew :app:testDebugUnitTest` |
| Widget-Bilder rendern | `WIDGET_SHOTS_DIR=/pfad ./gradlew :app:testDebugUnitTest` (in `android/`), Bilder danach nach `docs/screenshots/` kopieren |
| Beispiel-Snapshot für Kotlin-Tests erneuern | `UPDATE_WIDGET_SNAPSHOT=1 flutter test test/features/home_widgets` |

## Standort („In der Nähe“)

Der Standort läuft über einen eigenen Methodenkanal `ch.oevi/location`
(`android/app/src/main/kotlin/ch/oevi/oevi/LocationChannel.kt`,
`ios/Runner/LocationChannel.swift`), ohne Plugin und ohne Google Play
Services (ADR 0007). Berechtigungstexte: Android erklärt in der App
(`nearbyIntro*` in den ARB-Dateien), iOS über
`ios/Runner/<sprache>.lproj/InfoPlist.strings`. In Tests ersetzt
`FakeLocationSource` (`test/helpers/fake_location.dart`) den Kanal.

## Wetter

Echtes Wetter kommt von Open-Meteo (ADR 0008) für die erste
Lieblingshaltestelle, auf ≈ 1 km gerundet und höchstens stündlich.
`pumpOeviApp` setzt in Tests immer eine `FakeWeatherSource`
(`test/helpers/fake_weather.dart`) ein; eigenes Wetter über den Parameter
`weather:`.

## Limits der Fahrplan-API

Gemessen am 4. Dezember 2026 (Antwort-Header von
`api.opentransportdata.swiss/ojp20`, deckt sich mit der OJP-Beschreibung
von opentransportdata.swiss, Gratis-Stufe):

| Header | Wert | Bedeutung |
|---|---|---|
| `X-Ratelimit-Limit` | 50 | Abfragen pro Minute und Key |
| `X-Quota-Limit` | 20 000 | Abfragen pro Tag und Key |

- **Der Key steckt im APK**, alle Installationen teilen sich diese Limits.
  Für eine öffentliche Verteilung braucht es vorher den Mini-Proxy mit
  Caching (Roadmap v1.x), siehe [TODO.md](TODO.md).
- Überschreitungen liefern HTTP 429; Övi zeigt dann „Kurz verschnaufen“
  und den letzten Stand.
- **Datenmenge:** Eine Tafel mit 20 Abfahrten ist unkomprimiert ~63 KB, mit
  gzip ~6 KB. Der HTTP-Client (`dart:io`) fordert gzip von sich aus an
  (`Accept-Encoding: gzip`), die App profitiert also schon. Den Parameter
  `IncludeOperatingDays` ignoriert der Server (an jeder Position geprüft).

## Widgets

Die App schickt einen Snapshot der geladenen Abfahrten an die Widgets
(ADR 0010, Schema `docs/widget_snapshot.schema.json`); die Widgets fragen nie
selbst die API. Android: `android/app/src/main/kotlin/ch/oevi/oevi/widget/`.
iOS: `ios/OeviWidgets/` – das Erweiterungs-Target muss einmal in Xcode
angelegt werden, siehe `ios/OeviWidgets/README.md`.

Zum Ausprobieren: Favorit speichern, App kurz öffnen und schliessen, dann
„Övi – Abfahrten“ auf dem Startbildschirm hinzufügen. Antippen öffnet die
Tafel über `oevi://open/heute/haltestelle/<id>`
(`adb shell am start -d "oevi://open/heute/haltestelle/ch%3A1%3Asloid%3A3000"`).

## Pendel-Routinen

Routinen (ADR 0011) liegen unter `lib/features/routines/`. Die Prüfung
(`checkRoutine`) ist eine reine Funktion, die Hintergrundprüfung
(`runRoutineCheck`) bekommt Platzhalter für Mitteilungen und Planung
(`test/helpers/fake_routines.dart`). Der Einstieg im Hintergrund steht in
`lib/app/background.dart`.

Zum Ausprobieren auf einem Gerät: eine Routine anlegen, deren Zeitfenster
gerade läuft, die App schliessen und einige Minuten warten. Android und iOS
bestimmen selbst, wann die Prüfung genau läuft.

## Övi-Server

Proxy für Fahrplan und Wetter mit Zwischenspeicher, Limits und
Monitoring. Einrichtung in Dokploy, alle Einstellungen und Tests:
[server/README.md](../server/README.md).

```sh
cd server && dart test     # ohne Netz
```

## Echte Fahrplandaten prüfen

Mit Key lassen sich Anfragen von Hand gegen die API schicken, z. B. mit
einem kleinen Dart-Skript ausserhalb des Repos, das `HttpOjpTransport`
mit `Platform.environment['OJP_API_KEY']` nutzt. Antworten vor dem
Einchecken kürzen und anonymisieren (siehe
`packages/ojp_client/test/fixtures/README.md`). Den Key nie ausgeben,
loggen oder committen.

## Regeln

- **Keine Secrets im Repository.** Keys nur über `--dart-define(-from-file)`. CI prüft mit gitleaks.
- **Keine Tracking-, Analytics- oder Werbe-SDKs.** Ein Architekturtest prüft `pubspec.yaml`.
- **Kein Logging von Standorten, Haltestellen oder Anfragen.** Koordinaten werden vor dem Senden auf ca. 100 m gerundet, der Standort wird nie gespeichert und nur „während der Nutzung“ abgefragt.
- Neue Texte immer in **allen vier Sprachen** (CI bricht sonst ab).
- Neue Bildschirme brauchen einen Widget-Test und, falls visuell wichtig, ein Golden.
- Animationen respektieren „Bewegung reduzieren“ (`MediaQuery.disableAnimationsOf`).
- Material-Widgets kommen aus `package:material_ui` (nicht mehr aus `package:flutter/material.dart`).

## CI

`.github/workflows/ci.yml` führt aus:

1. Formatierung, Token-Check, Übersetzungs-Check, `flutter analyze --fatal-infos`
2. Tests der App (Unit, Widget, Golden, Architektur, Barrierefreiheit), von `ojp_client` und die Kotlin-Tests der Startbildschirm-Widgets
3. Coverage-Gates: App ≥ 85 % gesamt, ≥ 95 % für `core`, `domain`, `application`, `data`; `ojp_client` ≥ 95 %
4. Secret-Scan (gitleaks) und Schwachstellen-Scan (osv-scanner)
5. Release-APK (mit Debug-Schlüssel signiert) und iOS-Build ohne Signatur

APK und Screenshots jedes Laufs liegen 30 Tage als Download unter *Actions → Lauf → Artifacts* (`oevi-apk`, `oevi-screenshots`).

Golden-Bilder werden unter Linux erzeugt. Auf macOS oder Windows können sie leicht abweichen.

Architekturentscheide stehen in [docs/adr/](adr/).
