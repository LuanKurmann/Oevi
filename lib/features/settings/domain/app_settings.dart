import 'package:meta/meta.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';

/// Hell/Dunkel-Einstellung.
enum AppThemeMode { system, light, dark }

/// Unterstützte Sprachen (Haltestellennamen werden nie übersetzt).
const List<String> supportedLanguageCodes = ['de', 'fr', 'it', 'en'];

/// Darstellungs-Einstellungen. Werden nur lokal gespeichert.
@immutable
final class AppSettings {
  const new({
    this.accent = OeviAccent.fallback,
    this.themeMode = AppThemeMode.system,
    this.languageCode,
    this.liveWeather = true,
  });

  /// Akzentfarbe (färbt auch Övi).
  final OeviAccent accent;

  /// Hell, dunkel oder wie das System.
  final AppThemeMode themeMode;

  /// Gewählte Sprache, `null` = Systemsprache.
  final String? languageCode;

  /// Echtes Wetter für die erste Lieblingshaltestelle abfragen. Aus →
  /// keine einzige Wetter-Abfrage, die Övi-Welt folgt der Jahreszeit.
  final bool liveWeather;

  AppSettings copyWith({
    OeviAccent? accent,
    AppThemeMode? themeMode,
    String? Function()? languageCode,
    bool? liveWeather,
  }) => AppSettings(
    accent: accent ?? this.accent,
    themeMode: themeMode ?? this.themeMode,
    languageCode: languageCode != null ? languageCode() : this.languageCode,
    liveWeather: liveWeather ?? this.liveWeather,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.accent == accent &&
      other.themeMode == themeMode &&
      other.languageCode == languageCode &&
      other.liveWeather == liveWeather;

  @override
  int get hashCode => Object.hash(accent, themeMode, languageCode, liveWeather);
}
