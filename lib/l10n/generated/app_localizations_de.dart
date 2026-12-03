// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Övi';

  @override
  String get navToday => 'Heute';

  @override
  String get navSearch => 'Suchen';

  @override
  String get navDisruptions => 'Störungen';

  @override
  String get navMore => 'Mehr';

  @override
  String get greetingMorning => 'Guten Morgen';

  @override
  String get greetingDay => 'Hoi zäme';

  @override
  String get greetingEvening => 'Guten Abend';

  @override
  String get greetingNight => 'Gute Nacht';

  @override
  String get sceneSemantics =>
      'Illustration: Övi, das kleine Tram, fährt durch eine Schweizer Landschaft';

  @override
  String get emptyFavoritesTitle => 'Noch keine Favoriten';

  @override
  String get emptyFavoritesMessage =>
      'Speichere deine Haltestellen, dann siehst du hier auf einen Blick, wann es losgeht.';

  @override
  String get emptyFavoritesAction => 'Haltestelle suchen';

  @override
  String get searchComingTitle => 'Die Suche ist bald da';

  @override
  String get searchComingMessage =>
      'Övi lernt gerade alle Haltestellen der Schweiz kennen.';

  @override
  String get noDisruptionsTitle => 'Alles im Lot';

  @override
  String get noDisruptionsMessage =>
      'Für deine Linien sind keine Störungen bekannt.';

  @override
  String get moreAppearance => 'Darstellung';

  @override
  String get moreAppearanceSubtitle => 'Farbe, Hell/Dunkel, Sprache';

  @override
  String get morePrivacy => 'Datenschutz';

  @override
  String get morePrivacySubtitle => 'Kein Konto, kein Tracking';

  @override
  String get moreAbout => 'Über Övi';

  @override
  String get moreAboutSubtitle => 'Datenquellen und Lizenzen';

  @override
  String get appearanceAccentTitle => 'Welche Farbe hat dein Övi?';

  @override
  String get appearanceThemeTitle => 'Hell oder dunkel';

  @override
  String get appearanceThemeSystem => 'System';

  @override
  String get appearanceThemeLight => 'Hell';

  @override
  String get appearanceThemeDark => 'Dunkel';

  @override
  String get appearanceLanguageTitle => 'Sprache';

  @override
  String get appearanceLanguageSystem => 'Wie System';

  @override
  String accentSelected(String accent) {
    return '$accent, ausgewählt';
  }

  @override
  String mascotPreviewSemantics(String accent) {
    return 'Övi in der Farbe $accent';
  }

  @override
  String get privacyTitle => 'Deine Daten bleiben bei dir';

  @override
  String get privacyBody =>
      'Övi braucht kein Konto und sammelt keine Nutzungsdaten. Favoriten und Einstellungen werden nur auf diesem Gerät gespeichert. Für Fahrplanabfragen werden Haltestellen-Kennungen an opentransportdata.swiss übermittelt, deine IP-Adresse ist dabei technisch sichtbar.';

  @override
  String get aboutDataSource => 'Fahrplandaten: opentransportdata.swiss';

  @override
  String get aboutUnofficial =>
      'Övi ist keine offizielle App eines Transportunternehmens.';

  @override
  String get aboutLicenses => 'Open-Source-Lizenzen';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get appearanceWeatherTitle => 'Wetter in der Övi-Welt';

  @override
  String get appearanceWeatherHint =>
      'Vorerst passt das Wetter zur Jahreszeit. Hier kannst du jedes Wetter ausprobieren – bis zum nächsten Start der App.';

  @override
  String get weatherAuto => 'Automatisch';

  @override
  String get weatherClear => 'Sonnig';

  @override
  String get weatherCloudy => 'Bewölkt';

  @override
  String get weatherFog => 'Nebel';

  @override
  String get weatherRain => 'Regen';

  @override
  String get weatherThunderstorm => 'Gewitter';

  @override
  String get weatherSnow => 'Schnee';
}
