import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/settings/domain/app_settings.dart';
import 'package:oevi/features/settings/domain/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [SettingsRepository] auf Basis von `shared_preferences` (nur lokal).
///
/// Unbekannte oder beschädigte Werte fallen still auf Standardwerte zurück.
class SharedPrefsSettingsRepository implements SettingsRepository {
  new(this._prefs);

  final SharedPreferences _prefs;

  static const accentKey = 'settings.accent';
  static const themeModeKey = 'settings.themeMode';
  static const languageKey = 'settings.language';
  static const liveWeatherKey = 'settings.liveWeather';

  @override
  AppSettings load() {
    final language = _prefs.getString(languageKey);
    return AppSettings(
      accent: OeviAccent.fromId(_prefs.getString(accentKey)),
      themeMode: AppThemeMode.values.firstWhere(
        (m) => m.name == _prefs.getString(themeModeKey),
        orElse: () => AppThemeMode.system,
      ),
      languageCode: supportedLanguageCodes.contains(language) ? language : null,
      liveWeather: _prefs.getBool(liveWeatherKey) ?? true,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _prefs.setString(accentKey, settings.accent.id);
    await _prefs.setString(themeModeKey, settings.themeMode.name);
    await _prefs.setBool(liveWeatherKey, settings.liveWeather);
    final language = settings.languageCode;
    if (language == null) {
      await _prefs.remove(languageKey);
    } else {
      await _prefs.setString(languageKey, language);
    }
  }

  @override
  Future<void> clear() async {
    await _prefs.remove(accentKey);
    await _prefs.remove(themeModeKey);
    await _prefs.remove(languageKey);
    await _prefs.remove(liveWeatherKey);
  }
}
