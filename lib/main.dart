import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/app.dart';
import 'package:oevi/app/background.dart';
import 'package:oevi/core/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // Hintergrundprüfung der Pendel-Routinen (nur Einstieg, keine Abfrage).
  await initBackgroundWork();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const OeviApp(),
    ),
  );
}
