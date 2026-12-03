import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('it'),
  ];

  /// App-Name
  ///
  /// In de, this message translates to:
  /// **'Övi'**
  String get appTitle;

  /// Tab: Startseite mit Favoriten
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get navToday;

  /// Tab: Haltestellensuche
  ///
  /// In de, this message translates to:
  /// **'Suchen'**
  String get navSearch;

  /// Tab: Störungen
  ///
  /// In de, this message translates to:
  /// **'Störungen'**
  String get navDisruptions;

  /// Tab: Einstellungen und Infos
  ///
  /// In de, this message translates to:
  /// **'Mehr'**
  String get navMore;

  /// Begrüssung am Morgen
  ///
  /// In de, this message translates to:
  /// **'Guten Morgen'**
  String get greetingMorning;

  /// Begrüssung tagsüber
  ///
  /// In de, this message translates to:
  /// **'Hoi zäme'**
  String get greetingDay;

  /// Begrüssung am Abend
  ///
  /// In de, this message translates to:
  /// **'Guten Abend'**
  String get greetingEvening;

  /// Begrüssung in der Nacht
  ///
  /// In de, this message translates to:
  /// **'Gute Nacht'**
  String get greetingNight;

  /// Screenreader-Beschreibung der Kopfillustration
  ///
  /// In de, this message translates to:
  /// **'Illustration: Övi, das kleine Tram, fährt durch eine Schweizer Landschaft'**
  String get sceneSemantics;

  /// Leerzustand: keine Favoriten (Titel)
  ///
  /// In de, this message translates to:
  /// **'Noch keine Favoriten'**
  String get emptyFavoritesTitle;

  /// Leerzustand: keine Favoriten (Text)
  ///
  /// In de, this message translates to:
  /// **'Speichere deine Haltestellen, dann siehst du hier auf einen Blick, wann es losgeht.'**
  String get emptyFavoritesMessage;

  /// Button: zur Suche
  ///
  /// In de, this message translates to:
  /// **'Haltestelle suchen'**
  String get emptyFavoritesAction;

  /// Platzhalter Suche (Titel)
  ///
  /// In de, this message translates to:
  /// **'Die Suche ist bald da'**
  String get searchComingTitle;

  /// Platzhalter Suche (Text)
  ///
  /// In de, this message translates to:
  /// **'Övi lernt gerade alle Haltestellen der Schweiz kennen.'**
  String get searchComingMessage;

  /// Leerzustand: keine Störungen (Titel)
  ///
  /// In de, this message translates to:
  /// **'Alles im Lot'**
  String get noDisruptionsTitle;

  /// Leerzustand: keine Störungen (Text)
  ///
  /// In de, this message translates to:
  /// **'Für deine Linien sind keine Störungen bekannt.'**
  String get noDisruptionsMessage;

  /// Menüpunkt Darstellung
  ///
  /// In de, this message translates to:
  /// **'Darstellung'**
  String get moreAppearance;

  /// Untertitel Darstellung
  ///
  /// In de, this message translates to:
  /// **'Farbe, Hell/Dunkel, Sprache'**
  String get moreAppearanceSubtitle;

  /// Menüpunkt Datenschutz
  ///
  /// In de, this message translates to:
  /// **'Datenschutz'**
  String get morePrivacy;

  /// Untertitel Datenschutz
  ///
  /// In de, this message translates to:
  /// **'Kein Konto, kein Tracking'**
  String get morePrivacySubtitle;

  /// Menüpunkt Über Övi
  ///
  /// In de, this message translates to:
  /// **'Über Övi'**
  String get moreAbout;

  /// Untertitel Über Övi
  ///
  /// In de, this message translates to:
  /// **'Datenquellen und Lizenzen'**
  String get moreAboutSubtitle;

  /// Abschnitt Akzentfarbe
  ///
  /// In de, this message translates to:
  /// **'Welche Farbe hat dein Övi?'**
  String get appearanceAccentTitle;

  /// Abschnitt Hell/Dunkel
  ///
  /// In de, this message translates to:
  /// **'Hell oder dunkel'**
  String get appearanceThemeTitle;

  /// Option: wie System
  ///
  /// In de, this message translates to:
  /// **'System'**
  String get appearanceThemeSystem;

  /// Option: hell
  ///
  /// In de, this message translates to:
  /// **'Hell'**
  String get appearanceThemeLight;

  /// Option: dunkel
  ///
  /// In de, this message translates to:
  /// **'Dunkel'**
  String get appearanceThemeDark;

  /// Abschnitt Sprache
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get appearanceLanguageTitle;

  /// Option: Systemsprache
  ///
  /// In de, this message translates to:
  /// **'Wie System'**
  String get appearanceLanguageSystem;

  /// Screenreader: Akzent ist ausgewählt
  ///
  /// In de, this message translates to:
  /// **'{accent}, ausgewählt'**
  String accentSelected(String accent);

  /// Screenreader: Vorschau des Maskottchens
  ///
  /// In de, this message translates to:
  /// **'Övi in der Farbe {accent}'**
  String mascotPreviewSemantics(String accent);

  /// Titel Datenschutz-Seite
  ///
  /// In de, this message translates to:
  /// **'Deine Daten bleiben bei dir'**
  String get privacyTitle;

  /// Kurzfassung Datenschutz
  ///
  /// In de, this message translates to:
  /// **'Övi braucht kein Konto und sammelt keine Nutzungsdaten. Favoriten und Einstellungen werden nur auf diesem Gerät gespeichert. Für Fahrplanabfragen werden Haltestellen-Kennungen an opentransportdata.swiss übermittelt, deine IP-Adresse ist dabei technisch sichtbar.'**
  String get privacyBody;

  /// Hinweis auf die Datenquelle
  ///
  /// In de, this message translates to:
  /// **'Fahrplandaten: opentransportdata.swiss'**
  String get aboutDataSource;

  /// Hinweis: inoffizielle App
  ///
  /// In de, this message translates to:
  /// **'Övi ist keine offizielle App eines Transportunternehmens.'**
  String get aboutUnofficial;

  /// Button: Open-Source-Lizenzen
  ///
  /// In de, this message translates to:
  /// **'Open-Source-Lizenzen'**
  String get aboutLicenses;

  /// Versionsanzeige
  ///
  /// In de, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// Titel: Wetter-Vorschau in Darstellung
  ///
  /// In de, this message translates to:
  /// **'Wetter in der Övi-Welt'**
  String get appearanceWeatherTitle;

  /// Hinweis unter der Wetter-Vorschau
  ///
  /// In de, this message translates to:
  /// **'Vorerst passt das Wetter zur Jahreszeit. Hier kannst du jedes Wetter ausprobieren – bis zum nächsten Start der App.'**
  String get appearanceWeatherHint;

  /// Wetter-Vorschau: automatisch
  ///
  /// In de, this message translates to:
  /// **'Automatisch'**
  String get weatherAuto;

  /// Wetter: klar/sonnig
  ///
  /// In de, this message translates to:
  /// **'Sonnig'**
  String get weatherClear;

  /// Wetter: bewölkt
  ///
  /// In de, this message translates to:
  /// **'Bewölkt'**
  String get weatherCloudy;

  /// Wetter: Nebel
  ///
  /// In de, this message translates to:
  /// **'Nebel'**
  String get weatherFog;

  /// Wetter: Regen
  ///
  /// In de, this message translates to:
  /// **'Regen'**
  String get weatherRain;

  /// Wetter: Gewitter
  ///
  /// In de, this message translates to:
  /// **'Gewitter'**
  String get weatherThunderstorm;

  /// Wetter: Schnee
  ///
  /// In de, this message translates to:
  /// **'Schnee'**
  String get weatherSnow;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
