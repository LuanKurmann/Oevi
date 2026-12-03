# ADR 0002: Material-Widgets aus `material_ui`

**Status:** angenommen (Phase 0)

**Kontext:** Seit Flutter 3.47 ist `package:flutter/material.dart` veraltet. Die Material-Bibliothek liegt im eigenständigen Paket `material_ui`.

**Entscheid:** Die App importiert ausschliesslich `package:material_ui/material_ui.dart`. Die Übersetzungs-Delegates werden in `lib/app/app.dart` explizit gesetzt (`GlobalMaterialLocalizations.delegates` aus `material_ui`). Die generierte Liste `AppLocalizations.localizationsDelegates` verweist noch auf die alten Material-Übersetzungen und bricht deshalb die Navigationsleiste.

**Folgen:** Werkzeuge, die noch den alten Typ erwarten (z. B. `WidgetTester.pageBack`), funktionieren teils nicht. Tests tippen deshalb direkt auf `BackButton`.
