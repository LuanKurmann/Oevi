# ADR 0004: Design-Tokens als einzige Quelle

**Status:** angenommen (Phase 0)

**Kontext:** Farben, Schriften, Abstände und Bewegungen werden in Dart, in den SVG-Illustrationen und in der HTML-Vorschau gebraucht.

**Entscheid:** `design/tokens.json` ist die einzige Quelle. Daraus erzeugen Python-Skripte `lib/design_system/tokens/tokens.g.dart`, die SVGs und `design/preview.html`. CI prüft mit `generate_tokens.py --check`, ob der Dart-Code aktuell ist. Kontraste (WCAG 2.2 AA) werden in `test/design_system/theme_test.dart` für alle Akzentfarben in hell und dunkel geprüft.

**Folgen:** Farben werden nie direkt im Dart-Code geändert. Neue Akzentfarben brauchen nur einen Eintrag in `tokens.json` und Übersetzungen der Bezeichnung.
