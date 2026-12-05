import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/routines/application/routine_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

/// Einstieg für die Hintergrundprüfung der Routinen. Läuft in einer
/// eigenen Dart-Instanz ohne Oberfläche: liest Routinen und gesendete
/// Meldungen aus dem Speicher, fragt nur beobachtete Routinen ab und plant
/// die nächste Prüfung.
@pragma('vm:entry-point')
void routineCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    // Änderungen aus der App übernehmen.
    await prefs.reload();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    try {
      await container.read(routineCheckProvider)();
      return true;
    } on Object {
      // Nicht wiederholen lassen: die nächste Prüfung ist schon geplant
      // bzw. folgt beim nächsten App-Start.
      return true;
    } finally {
      container.dispose();
    }
  });
}

/// Meldet den Einstieg beim System an (einmal beim App-Start).
Future<void> initBackgroundWork() async {
  try {
    await Workmanager().initialize(routineCallbackDispatcher);
  } on Object {
    // Plattform ohne Hintergrundarbeit (z. B. Tests).
  }
}
