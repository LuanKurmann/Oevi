# ADR 0010: Startbildschirm-Widgets über einen Snapshot der App

**Status:** angenommen (Phase 3, Widgets)

## Kontext

Das Konzept (§3.1 E, §4.2.6) verlangt Widgets mit den nächsten Abfahrten
einer Lieblingshaltestelle, Övis Stimmung, Störungshinweis und Countdown.
Offene Fragen waren: Wer holt die Daten? Welche Android-Technik? Wie testen
wir native Darstellung ohne Gerät?

## Entscheid

1. **Die App liefert einen Snapshot, das Widget fragt nie selbst die API.**
   `lib/features/home_widgets/` baut aus den bereits geladenen Tafeln
   (`departureRepositoryProvider.peek`, keine zusätzlichen Anfragen) ein
   versioniertes JSON (v1, Schema `docs/widget_snapshot.schema.json`,
   höchstens 8 Favoriten × 10 Abfahrten) und schickt es über den eigenen
   Kanal `ch.oevi/widgets`. Gesendet wird höchstens einmal pro Minute, beim
   Verlassen der App und sofort nach Änderungen an den Favoriten; gleicher
   Inhalt wird nicht erneut gesendet.
   *Grund:* API-Limits (50/min, 20 000/Tag je Schlüssel), Akku, Datenschutz
   (keine Hintergrundabfragen), und der API-Schlüssel bleibt in der App.
2. **Android: klassische `RemoteViews` statt Jetpack Glance.** Glance zieht
   Compose samt Compiler-Plugin ins Projekt, nur für eine Liste mit sechs
   Zeilen. `RemoteViews` braucht keine zusätzliche Abhängigkeit, und der
   `Chronometer` zählt die nächste Abfahrt (unter 60 Minuten) ohne Neuzeichnen
   herunter. Nach jeder Abfahrt zeichnet ein ungenauer `AlarmManager`-Wecker
   neu, damit abgefahrene Kurse verschwinden; dazu `updatePeriodMillis` 30 min.
3. **iOS: WidgetKit mit App Group** `group.ch.oevi.oevi`. Die Zeitleiste hat
   einen Eintrag je Abfahrt, Countdown mit `Text(_, style: .timer)`, Auswahl
   des Favoriten per App Intent. Das Erweiterungs-Target muss einmal in Xcode
   angelegt werden (`ios/OeviWidgets/README.md`).
4. **Deep Link** `oevi://open/heute/haltestelle/<id>` öffnet die Tafel.
   Der Router löst die Kennung über Favoriten und Verlauf auf.
5. **Sprache der App:** Der Snapshot trägt `lang` (gewählte App-Sprache,
   sonst Systemsprache der App). Die Widgets nehmen ihre Texte in dieser
   Sprache, auch wenn das Handy eine andere Systemsprache hat; beim Wechsel
   der Sprache in Övi zeichnen sie sofort neu.
6. **Veraltet:** Daten älter als 30 Minuten oder aus dem Offline-Cache werden
   als „veraltet“ gekennzeichnet statt verschwiegen.
7. **Tests:** Snapshot-Inhalt und Schema in Dart; die Dart-Tests schreiben
   das Beispiel `android/app/src/test/resources/widget_snapshot.json`, das die
   Kotlin-Tests lesen (gleiches Format auf beiden Seiten). Robolectric rendert
   die echten Layouts in Bilder (`docs/screenshots/29_widget_*.png` ff.).

## Folgen

- Das Widget ist nur so frisch wie der letzte App-Besuch. Das ist bewusst so
  und wird im Widget angezeigt. Eine Hintergrundaktualisierung (WorkManager,
  BackgroundTasks) wäre eine spätere, eigene Entscheidung (docs/TODO.md).
- Störungs- und Pendel-Widget sowie Sperrbildschirm-Varianten fehlen noch.
- Native Widgets sind nicht auf einem echten Gerät getestet; der iOS-Teil
  ist ohne macOS nicht kompiliert.
