// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Övi';

  @override
  String get navToday => 'Today';

  @override
  String get navSearch => 'Search';

  @override
  String get navDisruptions => 'Disruptions';

  @override
  String get navMore => 'More';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingDay => 'Hello';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingNight => 'Good night';

  @override
  String get sceneSemantics =>
      'Illustration: Övi, the little tram, rides through a Swiss landscape';

  @override
  String get emptyFavoritesTitle => 'No favourites yet';

  @override
  String get emptyFavoritesMessage =>
      'Save your stops to see at a glance when you\'re off.';

  @override
  String get emptyFavoritesAction => 'Find a stop';

  @override
  String get searchComingTitle => 'Search is coming soon';

  @override
  String get searchComingMessage =>
      'Övi is learning every stop in Switzerland.';

  @override
  String get noDisruptionsTitle => 'All good';

  @override
  String get noDisruptionsMessage => 'No known disruptions on your lines.';

  @override
  String get moreAppearance => 'Appearance';

  @override
  String get moreAppearanceSubtitle => 'Colour, light/dark, language';

  @override
  String get morePrivacy => 'Privacy';

  @override
  String get morePrivacySubtitle => 'No account, no tracking';

  @override
  String get moreAbout => 'About Övi';

  @override
  String get moreAboutSubtitle => 'Data sources and licences';

  @override
  String get appearanceAccentTitle => 'What colour is your Övi?';

  @override
  String get appearanceThemeTitle => 'Light or dark';

  @override
  String get appearanceThemeSystem => 'System';

  @override
  String get appearanceThemeLight => 'Light';

  @override
  String get appearanceThemeDark => 'Dark';

  @override
  String get appearanceLanguageTitle => 'Language';

  @override
  String get appearanceLanguageSystem => 'Same as system';

  @override
  String accentSelected(String accent) {
    return '$accent, selected';
  }

  @override
  String mascotPreviewSemantics(String accent) {
    return 'Övi in $accent';
  }

  @override
  String get privacyTitle => 'Your data stays with you';

  @override
  String get privacyBody =>
      'Övi needs no account and collects no usage data. Favourites and settings are stored only on this device. For timetable queries, stop identifiers are sent to opentransportdata.swiss; your IP address is technically visible to it.';

  @override
  String get aboutDataSource => 'Timetable data: opentransportdata.swiss';

  @override
  String get aboutUnofficial =>
      'Övi is not an official app of any transport company.';

  @override
  String get aboutLicenses => 'Open-source licences';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get appearanceWeatherTitle => 'Weather in Övi’s world';

  @override
  String get appearanceWeatherHint =>
      'For now the weather follows the season. Try any weather here – until the app restarts.';

  @override
  String get weatherAuto => 'Automatic';

  @override
  String get weatherClear => 'Sunny';

  @override
  String get weatherCloudy => 'Cloudy';

  @override
  String get weatherFog => 'Fog';

  @override
  String get weatherRain => 'Rain';

  @override
  String get weatherThunderstorm => 'Thunderstorm';

  @override
  String get weatherSnow => 'Snow';
}
