# Övi – Design

| Datei/Ordner | Inhalt |
|---|---|
| `tokens.json` | **Einzige Quelle** für Farben, Akzentfarben, Schriften, Radien, Abstände, Bewegung |
| `assets/` | Generierte SVGs: Maskottchen, Piktogramme, Szenen, Leerzustände, App-Icon |
| `tools/generate_svgs.py` | Erzeugt alle SVGs aus den Tokens |
| `tools/build_preview.py` | Baut `preview.html` (animierte Galerie) |
| `preview.html` | Vorschau im Browser öffnen: Akzentfarben umschalten, Hell/Dunkel, Animationen |
| `KI_PROMPTS.md` | Prompts und Ablauf für KI-generierte Illustrationen |
| `assets/SOURCES.md` | Herkunft aller Assets |

## Neu generieren

```bash
python3 design/tools/generate_svgs.py
python3 design/tools/build_preview.py
```

SVGs nie von Hand ändern, sondern den Generator bzw. die Tokens anpassen und neu erzeugen.

## Entscheidungen

- **Schriften:** *Nunito* (Titel, Countdowns: rund und freundlich) und *Inter* (Text, Zeiten mit tabellarischen Ziffern). Beide unter SIL Open Font License, in der App gebündelt.
- **Standard-Akzent:** Petrol `#0E7C86`. Wählbar sind Petrol, Seeblau, Alpenglühen, Wiese, Lavendel und Aprikose, auf Android 12+ zusätzlich „Systemfarben“ (Material You). Övi nimmt die Akzentfarbe an.
- **Status-Farben** (pünktlich/verspätet/Ausfall) sind fix und unabhängig vom Akzent, immer mit Icon und Text kombiniert.
- **UI-Farben** entstehen in Flutter per `ColorScheme.fromSeed(seed)`; die Tonal Palette von Material 3 stellt die Kontraste sicher. Die Seed-Farben selbst werden nie direkt als Textfarbe verwendet.
- **Animation:** In der App mit Rive (State Machines). Die SVG-Gruppen tragen sprechende IDs (`eyes`, `mouth`, `clouds`, `oevi`, …) und können direkt als Ebenen importiert werden.
