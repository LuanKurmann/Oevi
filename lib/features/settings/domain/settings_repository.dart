import 'package:oevi/features/settings/domain/app_settings.dart';

/// Speichert und lädt die Einstellungen.
abstract interface class SettingsRepository {
  /// Gespeicherte Einstellungen oder Standardwerte.
  AppSettings load();

  /// Speichert [settings] lokal.
  Future<void> save(AppSettings settings);

  /// Löscht alle gespeicherten Einstellungen.
  Future<void> clear();
}
