import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:oevi/features/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  group('AppSettings', () {
    test('Standardwerte', () {
      const s = AppSettings();
      expect(s.accent, OeviAccent.fallback);
      expect(s.themeMode, AppThemeMode.system);
      expect(s.languageCode, isNull);
    });

    test('copyWith kann Sprache auf null setzen', () {
      const s = AppSettings(languageCode: 'fr');
      expect(s.copyWith().languageCode, 'fr');
      expect(s.copyWith(languageCode: () => null).languageCode, isNull);
      expect(
        s.copyWith(themeMode: AppThemeMode.dark).themeMode,
        AppThemeMode.dark,
      );
    });

    test('Gleichheit', () {
      expect(const AppSettings(), const AppSettings());
      expect(const AppSettings().hashCode, const AppSettings().hashCode);
      expect(const AppSettings(), isNot(const AppSettings(languageCode: 'it')));
    });
  });

  group('SharedPrefsSettingsRepository', () {
    test('leer → Standardwerte', () async {
      final repo = SharedPrefsSettingsRepository(await _prefs());
      expect(repo.load(), const AppSettings());
    });

    test('speichert und lädt alle Werte', () async {
      final repo = SharedPrefsSettingsRepository(await _prefs());
      const s = AppSettings(
        accent: OeviAccent.lavendel,
        themeMode: AppThemeMode.dark,
        languageCode: 'it',
      );
      await repo.save(s);
      expect(repo.load(), s);
      await repo.save(s.copyWith(languageCode: () => null));
      expect(repo.load().languageCode, isNull);
    });

    test('beschädigte Werte fallen auf Standard zurück', () async {
      final repo = SharedPrefsSettingsRepository(
        await _prefs({
          SharedPrefsSettingsRepository.accentKey: 'pink',
          SharedPrefsSettingsRepository.themeModeKey: 'neon',
          SharedPrefsSettingsRepository.languageKey: 'rm',
        }),
      );
      expect(repo.load(), const AppSettings());
    });

    test('clear entfernt alles', () async {
      final prefs = await _prefs();
      final repo = SharedPrefsSettingsRepository(prefs);
      await repo.save(const AppSettings(languageCode: 'en'));
      await repo.clear();
      expect(prefs.getKeys(), isEmpty);
    });
  });

  group('SettingsController', () {
    late SharedPreferences prefs;
    late ProviderContainer container;

    setUp(() async {
      prefs = await _prefs({SharedPrefsSettingsRepository.accentKey: 'wiese'});
      container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
    });
    tearDown(() => container.dispose());

    SettingsController controller() =>
        container.read(settingsControllerProvider.notifier);

    test('lädt gespeicherte Werte', () {
      expect(
        container.read(settingsControllerProvider).accent,
        OeviAccent.wiese,
      );
    });

    test('Änderungen wirken sofort und werden gespeichert', () async {
      await controller().setAccent(OeviAccent.aprikose);
      await controller().setThemeMode(AppThemeMode.light);
      await controller().setLanguage('fr');
      expect(
        container.read(settingsControllerProvider),
        const AppSettings(
          accent: OeviAccent.aprikose,
          themeMode: AppThemeMode.light,
          languageCode: 'fr',
        ),
      );
      expect(
        prefs.getString(SharedPrefsSettingsRepository.accentKey),
        'aprikose',
      );
      expect(prefs.getString(SharedPrefsSettingsRepository.languageKey), 'fr');
    });

    test('nicht unterstützte Sprache wird ignoriert', () async {
      await controller().setLanguage('rm');
      expect(container.read(settingsControllerProvider).languageCode, isNull);
      expect(
        prefs.getString(SharedPrefsSettingsRepository.languageKey),
        isNull,
      );
    });

    test('unveränderter Wert wird nicht erneut gespeichert', () async {
      await controller().setAccent(OeviAccent.wiese);
      expect(
        prefs.getString(SharedPrefsSettingsRepository.themeModeKey),
        isNull,
      );
    });
  });
}
