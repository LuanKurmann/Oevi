import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:oevi/features/settings/domain/app_settings.dart';
import 'package:oevi/features/settings/domain/settings_repository.dart';

/// Speicherort der Einstellungen.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SharedPrefsSettingsRepository(ref.watch(sharedPreferencesProvider)),
);

/// Aktuelle Einstellungen.
final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// Verwaltet die Einstellungen: sofort im UI wirksam, danach gespeichert.
class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> setAccent(OeviAccent accent) =>
      _update(state.copyWith(accent: accent));

  Future<void> setThemeMode(AppThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));

  /// Echtes Wetter ein- oder ausschalten.
  Future<void> setLiveWeather({required bool enabled}) =>
      _update(state.copyWith(liveWeather: enabled));

  /// [code] `null` = Systemsprache. Nicht unterstützte Sprachen werden
  /// ignoriert.
  Future<void> setLanguage(String? code) async {
    if (code != null && !supportedLanguageCodes.contains(code)) return;
    await _update(state.copyWith(languageCode: () => code));
  }

  Future<void> _update(AppSettings next) async {
    if (next == state) return;
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }
}

/// Sprache des Systems (in Tests austauschbar).
final systemLanguageProvider = Provider<String>(
  (ref) => PlatformDispatcher.instance.locale.languageCode,
);

/// Sprache für Inhalte vom Fahrplan (Störungstexte): gewählte App-Sprache,
/// sonst Systemsprache, sonst Deutsch.
final contentLanguageProvider = Provider<String>((ref) {
  final chosen = ref.watch(
    settingsControllerProvider.select((s) => s.languageCode),
  );
  if (chosen != null) return chosen;
  final system = ref.watch(systemLanguageProvider);
  return supportedLanguageCodes.contains(system) ? system : 'de';
});
