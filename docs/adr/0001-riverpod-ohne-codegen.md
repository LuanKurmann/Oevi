# ADR 0001: Riverpod 3 vorerst ohne Code-Generierung

**Status:** angenommen (Phase 0)

**Kontext:** Riverpod lässt sich mit oder ohne `riverpod_generator` nutzen. Code-Generierung bringt einen zusätzlichen `build_runner`-Schritt, langsamere CI und generierte Dateien.

**Entscheid:** Provider werden von Hand geschrieben (`Provider`, `NotifierProvider`). Abhängigkeiten werden in Tests über `overrides` ausgetauscht.

**Folgen:** Es ist etwas mehr Schreibarbeit nötig, dafür gibt es weniger Werkzeuge. Wird die Zahl der Provider unübersichtlich (ab Phase 3/4), wird der Entscheid neu geprüft. Eine Umstellung ist pro Provider möglich.
