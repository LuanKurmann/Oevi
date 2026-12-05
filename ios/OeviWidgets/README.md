# Övi-Widgets für iOS (WidgetKit)

Der Code für die Startbildschirm-Widgets liegt hier bereit. Das Ziel
(Target) für die Erweiterung ist aber **noch nicht** im Xcode-Projekt
eingetragen: Ein Widget-Target lässt sich nur sauber mit Xcode anlegen, und
in der Entwicklungsumgebung ohne macOS kann der Code nicht kompiliert werden.

Die App-Seite ist bereits eingebunden: `Runner/WidgetChannel.swift` nimmt den
Snapshot über den Kanal `ch.oevi/widgets` entgegen, legt ihn in der App Group
`group.ch.oevi.oevi` ab und ruft `WidgetCenter.shared.reloadAllTimelines()`.
Ohne App Group passiert einfach nichts.

## Einmalig in Xcode einrichten

1. `ios/Runner.xcworkspace` öffnen.
2. *File → New → Target… → Widget Extension*, Name `OeviWidgets`,
   „Include Configuration App Intent“ **aus**, Deployment Target iOS 17.
   Die von Xcode erzeugten Beispieldateien löschen.
3. Die Dateien dieses Ordners zum neuen Target hinzufügen
   (`OeviWidgets.swift`, `WidgetSnapshot.swift`, `DeparturesView.swift`,
   `ExtraWidgets.swift` (Pendeln, Störungen),
   `Assets.xcassets`, `*.lproj/Localizable.strings`, `Info.plist`).
4. *Signing & Capabilities* → **App Groups** → `group.ch.oevi.oevi`,
   und zwar für **Runner und OeviWidgets**. Als Entitlements-Dateien
   `Runner/Runner.entitlements` und `OeviWidgets/OeviWidgets.entitlements`
   eintragen (`CODE_SIGN_ENTITLEMENTS`).
5. Bundle-ID der Erweiterung: `ch.oevi.oevi.OeviWidgets`.
6. Bauen, App starten, eine Lieblingshaltestelle speichern, Widget auf dem
   Startbildschirm hinzufügen.

## Verhalten (gleich wie Android, siehe ADR 0010)

- Das Widget fragt **nie** selbst die API ab; es zeigt nur, was die App
  zuletzt geladen hat (höchstens 10 Abfahrten je Favorit).
- Die Zeitleiste enthält einen Eintrag je Abfahrt, damit abgefahrene Kurse
  verschwinden; die nächste Abfahrt zählt mit `Text(_, style: .timer)` herunter.
- Daten älter als 30 Minuten werden als „veraltet“ markiert.
- Antippen öffnet `oevi://open/heute/haltestelle/<id>` (URL-Schema ist in
  `Runner/Info.plist` eingetragen).
- Die Haltestelle wählt man über „Widget bearbeiten“ (App Intent). Ohne
  Wahl zeigt das Widget die gerade laufende Pendel-Routine, sonst den ersten
  Favoriten; an Beginn und Ende der Zeitfenster gibt es eigene Einträge in
  der Zeitleiste.
