# ADR 0011: Pendel-Routinen mit lokaler Hintergrundprüfung

**Status:** angenommen (Phase 4, Routinen und Benachrichtigungen)

## Kontext

Das Konzept (§3.1 D, §5.7) beschreibt Routinen: Haltestelle mit Linien-
oder Richtungsfilter, Wochentagen und Zeitfenster. Vor und während des
Zeitfensters soll Övi Ausfälle, Verspätungen, Gleiswechsel und
Störungsmeldungen melden, ohne Server und ohne Konto.

## Entscheid

1. **Daten nur lokal.** Routinen liegen in den SharedPreferences
   (`routines.v1`), gesendete Meldungen mit Zeitstempel in `routines.sent.v1`
   (nach zwei Tagen gelöscht).
2. **Entscheidung als reine Funktion.** `checkRoutine` (Domain) bekommt
   Routine, Tafel und Zeit und liefert Meldungen mit eindeutigem Schlüssel
   (Fahrt + Art + Wert). Eine Verspätung wird erneut gemeldet, wenn sie um
   eine weitere Schwelle wächst (z. B. 3 → 6 Minuten).
3. **Hintergrund mit `workmanager`, Mitteilungen mit
   `flutter_local_notifications`.** Die eigene Lösung wie beim Standort
   (ADR 0007) hätte hier eine zweite Dart-Instanz im Hintergrund mit allen
   Plugins nachbauen müssen; beide Pakete sind verbreitet, quelloffen und
   ohne Server.
4. **Gezielt planen statt dauernd laufen.** Es gibt nur eine geplante
   Aufgabe (`ch.oevi.routineCheck`). Sie läuft ab 30 Minuten vor Beginn bis
   zum Ende eines Zeitfensters etwa alle 5 Minuten, sonst erst wieder zum
   nächsten Fensterbeginn. API-Abfragen gibt es nur für Routinen, die gerade
   beobachtet werden. Pro Routine und Tag sind das rund 12 Abfragen.
   Android (WorkManager) und iOS (BGAppRefreshTask) garantieren keine
   genauen Zeiten; iOS entscheidet selbst, ob und wann es die App weckt.
5. **Erlaubnis erst beim Speichern** einer Routine mit Benachrichtigungen,
   damit klar ist, wofür. Ohne Erlaubnis zeigt „Heute“ den Status trotzdem.
6. **„Heute“ und Widget.** Eine laufende Routine erscheint oben auf
   „Heute“ mit Ampel (Text und Farbe) und „Heute nicht“. Das Widget auf
   „Automatisch“ zeigt die laufende Routine; die Zeitfenster stehen im
   Snapshot (`window`), damit das Widget ohne App wechseln kann.

## Folgen

- Neue Abhängigkeiten: `workmanager`, `flutter_local_notifications`
  (Android: Desugaring, compileSdk 37; iOS: `BGTaskSchedulerPermittedIdentifiers`,
  Hintergrundmodus `fetch`).
- `workmanager_android` nutzt noch das Kotlin-Gradle-Plugin; Flutter warnt,
  dass künftige Versionen das nicht mehr bauen. Bei einem Flutter-Update
  prüfen (docs/TODO.md).
- Hintergrund und Benachrichtigungen sind nur mit Tests der Logik und
  Platzhaltern geprüft, nicht auf echten Geräten.
- Ruhezeit (Standard 22:00–06:00, einstellbar): Meldungen in dieser Zeit
  werden nicht gezeigt, aber als erledigt vermerkt.
- Eigenes Pendel-Widget mit Ampel (gleiche Regeln wie die Statuskarte, die
  Verspätungsschwelle steht im Snapshot unter `window.delay`) und ein
  Störungs-Widget für die Lieblingshaltestellen.
- Neue Störungsmeldungen ohne passende Abfahrt fehlen noch.
