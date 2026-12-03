# ADR 0005: Lebendige Szene mit CustomPainter, Rive später

**Status:** angenommen (Phase 0/2)

**Kontext:** Das Kopfbild soll lebendig sein: Övi fährt als Tram, Wolken ziehen, Schnee fällt, Sterne funkeln, Rauch steigt auf. Das Konzept sah dafür Rive vor. Dafür fehlen aber noch die Rive-Dateien und ein Rive-Editor-Workflow.

**Entscheid:** Die Szene besteht aus Ebenen:

1. Himmel als `CustomPainter`
2. Landschaft als statisches SVG (`*_land.svg`)
3. See-Glitzer und Rauch als `CustomPainter`
4. Övi: SVG-Wagenkasten, Räder als `CustomPainter`
5. Wetter als `CustomPainter`

Alle Ebenen hängen an einer gemeinsamen Uhr (ein `Ticker`). Die Bewegungen sind reine Funktionen der Zeit:

- `OeviDrive` für die Fahrphysik
- `SceneLayout` für Teilchen, Wolken und Sterne

Diese Funktionen liegen in `domain/` und sind vollständig getestet.

**Folgen:**

- Kein zusätzliches Paket und kleine Assets.
- Die Bewegungen sind testbar und deterministisch: Standbilder für Goldens und Screenshots entstehen zum Zeitpunkt `AnimatedScene.staticTime`.
- Bei «Bewegung reduzieren» läuft keine Uhr.
- Positionen, die in SVG und Dart vorkommen (Halt, Kamine), sind an beiden Stellen mit Querverweis kommentiert.
- Feinere Figuren-Animationen (Mimik, Gesten) bleiben für Rive vorgesehen.

## Nachtrag: Wetter

Die Szene kennt sechs Wetterlagen (`WeatherCondition`: sonnig, bewölkt,
Nebel, Regen, Gewitter, Schnee). `SceneEffects.forScene` übersetzt Wetter,
Tageszeit und Jahreszeit in Stärken (Sonne/Mond/Sterne 0…1, Bewölkungsgrad,
Abdunkelung, Regenmenge, Blitz, Nebel, Licht an Övi); die Painter zeichnen
nur noch, was dort steht. Bei Regen und Gewitter schaut Övi besorgt und
fährt mit Licht.

Bis echte Wetterdaten angebunden sind (nach Phase 1, über die Koordinaten
der ersten Favoriten-Haltestelle, gerundet und zwischengespeichert), folgt
das Wetter der Jahreszeit (Winter → Schnee, sonst sonnig). Unter
*Darstellung → Wetter in der Övi-Welt* lässt sich jede Lage ausprobieren;
diese Vorschau wird bewusst nicht gespeichert.
