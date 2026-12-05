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
  /// **'Kein Konto, kein Tracking, Impressum'**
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
  /// **'Övi braucht kein Konto und sammelt keine Nutzungsdaten. Favoriten, Suchverlauf, Einstellungen und zwischengespeicherte Abfahrten bleiben nur auf diesem Gerät. Für Fahrplanabfragen werden Suchbegriffe, Haltestellen-Kennungen sowie Start und Ziel einer Verbindung an opentransportdata.swiss übermittelt, diese Anfragen laufen über den Övi-Server bei Infomaniak in der Schweiz. Er sieht deine IP-Adresse nur kurz für das Limit je Gerät und speichert weder sie noch die Anfragen; opentransportdata.swiss und Open-Meteo sehen nur den Server. Den Standort nutzt Övi nur, wenn du «In der Nähe» öffnest oder bei einer Verbindung «Mein Standort» wählst und es erlaubst, und nur, solange die App offen ist. Er wird vor dem Senden auf rund 100 m gerundet und nie gespeichert. Für das Wetter der Övi-Welt fragt Övi höchstens stündlich Open-Meteo nach dem Wetter bei deiner ersten Lieblingshaltestelle, auf rund 1 km gerundet. Das lässt sich unter Darstellung ausschalten. Pendel-Routinen (Haltestelle, Richtungen, Tage, Zeitfenster) bleiben ebenfalls nur auf diesem Gerät. Damit Övi dich warnen kann, fragt die App im Hintergrund nur ab 30 Minuten vor bis zum Ende eines Zeitfensters die Abfahrten dieser Haltestelle ab, höchstens etwa alle 5 Minuten. Benachrichtigungen entstehen auf dem Gerät, es gibt keinen Push-Dienst.'**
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
  /// **'Ohne Favoriten oder ausgeschaltet folgt das Wetter der Jahreszeit. Zum Ausprobieren kannst du hier jedes Wetter wählen – bis zum nächsten Start der App.'**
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

  /// Platzhalter im Suchfeld
  ///
  /// In de, this message translates to:
  /// **'Haltestelle suchen'**
  String get searchHint;

  /// Button: Suchfeld leeren
  ///
  /// In de, this message translates to:
  /// **'Eingabe löschen'**
  String get searchClear;

  /// Überschrift Suchverlauf
  ///
  /// In de, this message translates to:
  /// **'Zuletzt gesucht'**
  String get searchRecentTitle;

  /// Button: Suchverlauf löschen
  ///
  /// In de, this message translates to:
  /// **'Verlauf löschen'**
  String get searchRecentClear;

  /// Titel der leeren Suche
  ///
  /// In de, this message translates to:
  /// **'Wohin geht’s?'**
  String get searchIdleTitle;

  /// Text der leeren Suche
  ///
  /// In de, this message translates to:
  /// **'Tippe den Namen einer Haltestelle ein – Övi hält Ausschau.'**
  String get searchIdleMessage;

  /// Suche läuft
  ///
  /// In de, this message translates to:
  /// **'Övi hält Ausschau …'**
  String get searchLoading;

  /// Titel: keine Treffer
  ///
  /// In de, this message translates to:
  /// **'Nichts gefunden'**
  String get searchNoResultsTitle;

  /// Text: keine Treffer
  ///
  /// In de, this message translates to:
  /// **'Zu «{query}» kennt Övi keine Haltestelle. Vielleicht ein Tippfehler?'**
  String searchNoResultsMessage(String query);

  /// Button: Favorit hinzufügen
  ///
  /// In de, this message translates to:
  /// **'Als Favorit speichern'**
  String get favoriteAdd;

  /// Button: Favorit entfernen
  ///
  /// In de, this message translates to:
  /// **'Favorit entfernen'**
  String get favoriteRemove;

  /// Meldung: Favorit hinzugefügt
  ///
  /// In de, this message translates to:
  /// **'{name} ist jetzt ein Favorit'**
  String favoriteAdded(String name);

  /// Meldung: Favorit entfernt
  ///
  /// In de, this message translates to:
  /// **'{name} entfernt'**
  String favoriteRemoved(String name);

  /// Button: rückgängig machen
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get undo;

  /// Überschrift Favoriten auf der Startseite
  ///
  /// In de, this message translates to:
  /// **'Meine Haltestellen'**
  String get favoritesTitle;

  /// Menü: Favorit bearbeiten
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get favoriteEdit;

  /// Titel Dialog Favorit bearbeiten
  ///
  /// In de, this message translates to:
  /// **'Favorit bearbeiten'**
  String get favoriteEditTitle;

  /// Feld: eigener Name
  ///
  /// In de, this message translates to:
  /// **'Eigener Name'**
  String get favoriteNameLabel;

  /// Überschrift Symbolwahl
  ///
  /// In de, this message translates to:
  /// **'Symbol'**
  String get favoriteIconLabel;

  /// Symbolwahl: kein Symbol
  ///
  /// In de, this message translates to:
  /// **'Ohne'**
  String get favoriteNoIcon;

  /// Semantik: Menü eines Favoriten
  ///
  /// In de, this message translates to:
  /// **'Optionen für {name}'**
  String favoriteOptions(String name);

  /// Aktion: Favorit nach oben
  ///
  /// In de, this message translates to:
  /// **'Nach oben'**
  String get favoriteMoveUp;

  /// Aktion: Favorit nach unten
  ///
  /// In de, this message translates to:
  /// **'Nach unten'**
  String get favoriteMoveDown;

  /// Link zur Tafel
  ///
  /// In de, this message translates to:
  /// **'Alle Abfahrten'**
  String get favoriteAllDepartures;

  /// Button: speichern
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get save;

  /// Button: abbrechen
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// Button: erneut versuchen
  ///
  /// In de, this message translates to:
  /// **'Nochmals versuchen'**
  String get retry;

  /// Button/Semantik: aktualisieren
  ///
  /// In de, this message translates to:
  /// **'Aktualisieren'**
  String get refresh;

  /// Tafel lädt
  ///
  /// In de, this message translates to:
  /// **'Övi holt die Abfahrten …'**
  String get boardLoading;

  /// Zeitstempel der Tafel
  ///
  /// In de, this message translates to:
  /// **'Stand {time}'**
  String boardUpdatedAt(String time);

  /// Hinweis: veralteter Stand
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung – das ist der Stand von {time}.'**
  String boardOfflineBanner(String time);

  /// Titel: leere Tafel
  ///
  /// In de, this message translates to:
  /// **'Gerade fährt hier nichts'**
  String get boardEmptyTitle;

  /// Text: leere Tafel
  ///
  /// In de, this message translates to:
  /// **'Övi macht ein Nickerchen. Schau später nochmals vorbei.'**
  String get boardEmptyMessage;

  /// Text: Filter ohne Treffer
  ///
  /// In de, this message translates to:
  /// **'Mit diesem Filter fährt gerade nichts.'**
  String get boardFilteredEmpty;

  /// Filter: alle Verkehrsmittel
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get filterAll;

  /// Button: Filter zurücksetzen
  ///
  /// In de, this message translates to:
  /// **'Filter zurücksetzen'**
  String get filterReset;

  /// Fehler: offline
  ///
  /// In de, this message translates to:
  /// **'Funkloch'**
  String get failureOfflineTitle;

  /// Fehlertext offline
  ///
  /// In de, this message translates to:
  /// **'Övi steckt im Funkloch. Prüfe deine Verbindung.'**
  String get failureOfflineMessage;

  /// Fehler: Kontingent
  ///
  /// In de, this message translates to:
  /// **'Kurz verschnaufen'**
  String get failureRateLimitedTitle;

  /// Fehlertext Kontingent
  ///
  /// In de, this message translates to:
  /// **'Gerade fragen sehr viele nach. Versuch es in einer Minute nochmals.'**
  String get failureRateLimitedMessage;

  /// Fehler: Zugang
  ///
  /// In de, this message translates to:
  /// **'Kein Zugang'**
  String get failureUnauthorizedTitle;

  /// Fehlertext Zugang
  ///
  /// In de, this message translates to:
  /// **'Der Zugang zum Fahrplan klemmt. Ein App-Update behebt das.'**
  String get failureUnauthorizedMessage;

  /// Fehler: Dienst
  ///
  /// In de, this message translates to:
  /// **'Fahrplan gestört'**
  String get failureServiceTitle;

  /// Fehlertext Dienst
  ///
  /// In de, this message translates to:
  /// **'Der Fahrplandienst hat gerade Mühe. Versuch es gleich nochmals.'**
  String get failureServiceMessage;

  /// Fehler: Daten
  ///
  /// In de, this message translates to:
  /// **'Unerwartete Antwort'**
  String get failureInvalidTitle;

  /// Fehlertext Daten
  ///
  /// In de, this message translates to:
  /// **'Övi versteht die Antwort des Fahrplans nicht.'**
  String get failureInvalidMessage;

  /// Fehler: unbekannt
  ///
  /// In de, this message translates to:
  /// **'Övi hat sich verfahren'**
  String get failureUnknownTitle;

  /// Fehlertext unbekannt
  ///
  /// In de, this message translates to:
  /// **'Da lief etwas schief. Versuch es nochmals.'**
  String get failureUnknownMessage;

  /// Abfahrt jetzt (kurz)
  ///
  /// In de, this message translates to:
  /// **'jetzt'**
  String get departureNow;

  /// Countdown kurz
  ///
  /// In de, this message translates to:
  /// **'in {minutes}′'**
  String departureInMinutes(int minutes);

  /// Abfahrt fällt aus
  ///
  /// In de, this message translates to:
  /// **'Fällt aus'**
  String get departureCancelled;

  /// Verspätung kurz
  ///
  /// In de, this message translates to:
  /// **'+{minutes}′'**
  String departureDelay(int minutes);

  /// Gleis (Bahn)
  ///
  /// In de, this message translates to:
  /// **'Gl. {quay}'**
  String departureQuay(String quay);

  /// Kante (Bus/Tram)
  ///
  /// In de, this message translates to:
  /// **'Kante {quay}'**
  String departureEdge(String quay);

  /// Hinweis Gleisänderung
  ///
  /// In de, this message translates to:
  /// **'Gleisänderung'**
  String get departureQuayChanged;

  /// Hinweis Störung
  ///
  /// In de, this message translates to:
  /// **'Störung'**
  String get departureDisruption;

  /// Screenreader: Linie und Ziel
  ///
  /// In de, this message translates to:
  /// **'{mode} {line} nach {destination}'**
  String departureSemantics(String mode, String line, String destination);

  /// Screenreader: Countdown
  ///
  /// In de, this message translates to:
  /// **'{minutes, plural, =1{in 1 Minute} other{in {minutes} Minuten}}'**
  String departureInMinutesLong(int minutes);

  /// Screenreader: Uhrzeit
  ///
  /// In de, this message translates to:
  /// **'um {time}'**
  String departureAtLong(String time);

  /// Screenreader: Verspätung
  ///
  /// In de, this message translates to:
  /// **'{minutes, plural, =1{1 Minute später} other{{minutes} Minuten später}}'**
  String departureDelayLong(int minutes);

  /// Screenreader: Gleisänderung
  ///
  /// In de, this message translates to:
  /// **'Gleisänderung, neu {quay}'**
  String departureQuayChangedLong(String quay);

  /// Verkehrsmittel
  ///
  /// In de, this message translates to:
  /// **'Zug'**
  String get modeTrain;

  /// Verkehrsmittel
  ///
  /// In de, this message translates to:
  /// **'S-Bahn'**
  String get modeSbahn;

  /// Verkehrsmittel
  ///
  /// In de, this message translates to:
  /// **'Tram'**
  String get modeTram;

  /// Verkehrsmittel
  ///
  /// In de, this message translates to:
  /// **'Bus'**
  String get modeBus;

  /// Verkehrsmittel
  ///
  /// In de, this message translates to:
  /// **'Schiff'**
  String get modeShip;

  /// Verkehrsmittel
  ///
  /// In de, this message translates to:
  /// **'Luftseilbahn'**
  String get modeCablecar;

  /// Verkehrsmittel
  ///
  /// In de, this message translates to:
  /// **'Standseilbahn'**
  String get modeFunicular;

  /// Verkehrsmittel
  ///
  /// In de, this message translates to:
  /// **'Zahnradbahn'**
  String get modeCogwheel;

  /// Verkehrsmittel
  ///
  /// In de, this message translates to:
  /// **'Metro'**
  String get modeMetro;

  /// Verkehrsmittel
  ///
  /// In de, this message translates to:
  /// **'Anderes'**
  String get modeOther;

  /// Hinweis Demo-Modus
  ///
  /// In de, this message translates to:
  /// **'Demo-Fahrplan: Övi zeigt erfundene Abfahrten, weil dieser Version der Zugang zur Fahrplan-API fehlt.'**
  String get demoBanner;

  /// Überschrift „In der Nähe“
  ///
  /// In de, this message translates to:
  /// **'In der Nähe'**
  String get nearbyTitle;

  /// Untertitel des Einstiegs in der Suche
  ///
  /// In de, this message translates to:
  /// **'Haltestellen rund um dich'**
  String get nearbyEntrySubtitle;

  /// Einwilligung: Titel
  ///
  /// In de, this message translates to:
  /// **'Was fährt hier in der Nähe?'**
  String get nearbyIntroTitle;

  /// Einwilligung: Erklärung
  ///
  /// In de, this message translates to:
  /// **'Dafür braucht Övi deinen Standort – nur jetzt und nur, solange die App offen ist. Er wird auf rund 100 m gerundet, bevor er an den Fahrplan geht, und nirgends gespeichert.'**
  String get nearbyIntroMessage;

  /// Einwilligung: Knopf
  ///
  /// In de, this message translates to:
  /// **'Standort verwenden'**
  String get nearbyIntroAllow;

  /// Ladezustand
  ///
  /// In de, this message translates to:
  /// **'Övi schaut sich um …'**
  String get nearbyLocating;

  /// Keine Treffer: Titel
  ///
  /// In de, this message translates to:
  /// **'Weit und breit keine Haltestelle'**
  String get nearbyEmptyTitle;

  /// Keine Treffer: Text
  ///
  /// In de, this message translates to:
  /// **'Auch im Umkreis von 5 km hat Övi nichts gefunden. Suche die Haltestelle lieber mit Namen.'**
  String get nearbyEmptyMessage;

  /// Erlaubnis abgelehnt: Titel
  ///
  /// In de, this message translates to:
  /// **'Kein Standort, kein Radar'**
  String get nearbyDeniedTitle;

  /// Erlaubnis abgelehnt: Text
  ///
  /// In de, this message translates to:
  /// **'Ohne deine Erlaubnis findet Övi keine Haltestellen in der Nähe. Die Suche per Name funktioniert natürlich trotzdem.'**
  String get nearbyDeniedMessage;

  /// Erlaubnis dauerhaft abgelehnt
  ///
  /// In de, this message translates to:
  /// **'Der Standortzugriff ist ausgeschaltet. Du kannst ihn in den Einstellungen erlauben – am besten «nur während der Nutzung».'**
  String get nearbyDeniedForeverMessage;

  /// Knopf: erneut fragen
  ///
  /// In de, this message translates to:
  /// **'Nochmals fragen'**
  String get nearbyAskAgain;

  /// Knopf: Einstellungen öffnen
  ///
  /// In de, this message translates to:
  /// **'Einstellungen öffnen'**
  String get nearbyOpenSettings;

  /// Standortdienste aus: Titel
  ///
  /// In de, this message translates to:
  /// **'Standortdienste sind aus'**
  String get nearbyServiceOffTitle;

  /// Standortdienste aus: Text
  ///
  /// In de, this message translates to:
  /// **'Schalte die Standortdienste ein und versuch es nochmals.'**
  String get nearbyServiceOffMessage;

  /// Standort nicht gefunden: Titel
  ///
  /// In de, this message translates to:
  /// **'Övi findet dich nicht'**
  String get nearbyUnavailableTitle;

  /// Standort nicht gefunden: Text
  ///
  /// In de, this message translates to:
  /// **'Dein Standort liess sich gerade nicht bestimmen. Unter freiem Himmel klappt es oft besser.'**
  String get nearbyUnavailableMessage;

  /// Hinweis ungefährer Standort
  ///
  /// In de, this message translates to:
  /// **'Nur ungefährer Standort: Die Entfernungen können daneben liegen.'**
  String get nearbyApproximate;

  /// Entfernung in Metern
  ///
  /// In de, this message translates to:
  /// **'{meters} m'**
  String nearbyDistanceMeters(int meters);

  /// Entfernung in Kilometern
  ///
  /// In de, this message translates to:
  /// **'{km} km'**
  String nearbyDistanceKm(double km);

  /// Gehzeit kurz
  ///
  /// In de, this message translates to:
  /// **'{minutes} Min. zu Fuss'**
  String nearbyWalk(int minutes);

  /// Screenreader: Treffer
  ///
  /// In de, this message translates to:
  /// **'{name}, {distance} entfernt, {walk}'**
  String nearbyStopSemantics(String name, String distance, String walk);

  /// Screenreader: Radar
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Radar: keine Haltestelle gefunden} =1{Radar: 1 Haltestelle in der Nähe} other{Radar: {count} Haltestellen in der Nähe}}'**
  String nearbyRadarSemantics(int count);

  /// Temperatur kurz
  ///
  /// In de, this message translates to:
  /// **'{temp}°'**
  String weatherTemperature(int temp);

  /// Screenreader: Wetter-Plakette
  ///
  /// In de, this message translates to:
  /// **'Wetter bei {place}: {condition}, {temp} Grad'**
  String weatherBadgeSemantics(String condition, int temp, String place);

  /// Screenreader: Wetter-Plakette ohne Temperatur
  ///
  /// In de, this message translates to:
  /// **'Wetter bei {place}: {condition}'**
  String weatherBadgeSemanticsNoTemp(String condition, String place);

  /// Schalter: echtes Wetter
  ///
  /// In de, this message translates to:
  /// **'Echtes Wetter'**
  String get appearanceLiveWeather;

  /// Schalter: Erklärung
  ///
  /// In de, this message translates to:
  /// **'Stündlich für deine erste Lieblingshaltestelle, auf rund 1 km gerundet.'**
  String get appearanceLiveWeatherHint;

  /// Quellenangabe Wetter (CC BY 4.0)
  ///
  /// In de, this message translates to:
  /// **'Wetterdaten: Open-Meteo.com (CC BY 4.0), mit Modellen von MeteoSchweiz'**
  String get aboutWeatherSource;

  /// Status: gilt jetzt
  ///
  /// In de, this message translates to:
  /// **'Gilt jetzt'**
  String get disruptionActive;

  /// Status: gilt jetzt bis
  ///
  /// In de, this message translates to:
  /// **'Gilt jetzt · bis {when}'**
  String disruptionActiveUntil(String when);

  /// Status: geplant ab
  ///
  /// In de, this message translates to:
  /// **'Geplant ab {when}'**
  String disruptionPlannedFrom(String when);

  /// Zeitpunkt heute
  ///
  /// In de, this message translates to:
  /// **'heute {time}'**
  String disruptionToday(String time);

  /// Zeitpunkt morgen
  ///
  /// In de, this message translates to:
  /// **'morgen {time}'**
  String disruptionTomorrow(String time);

  /// Ursache
  ///
  /// In de, this message translates to:
  /// **'Bauarbeiten'**
  String get disruptionCauseConstruction;

  /// Ursache
  ///
  /// In de, this message translates to:
  /// **'Wetter'**
  String get disruptionCauseWeather;

  /// Ursache
  ///
  /// In de, this message translates to:
  /// **'Technische Störung'**
  String get disruptionCauseTechnical;

  /// Ursache
  ///
  /// In de, this message translates to:
  /// **'Unfall'**
  String get disruptionCauseAccident;

  /// Ursache
  ///
  /// In de, this message translates to:
  /// **'Veranstaltung'**
  String get disruptionCauseEvent;

  /// Ursache
  ///
  /// In de, this message translates to:
  /// **'Störung'**
  String get disruptionCauseOther;

  /// Art: geplant
  ///
  /// In de, this message translates to:
  /// **'Geplant'**
  String get disruptionPlanned;

  /// Art: unvorhergesehen
  ///
  /// In de, this message translates to:
  /// **'Unvorhergesehen'**
  String get disruptionUnplanned;

  /// Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Grund'**
  String get disruptionReason;

  /// Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Was heisst das?'**
  String get disruptionConsequence;

  /// Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Empfehlung'**
  String get disruptionRecommendation;

  /// Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Details'**
  String get disruptionDescription;

  /// Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Dauer'**
  String get disruptionDuration;

  /// Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Betroffene Linien'**
  String get disruptionLines;

  /// Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Betroffene Haltestellen'**
  String get disruptionStops;

  /// Weitere Haltestellen
  ///
  /// In de, this message translates to:
  /// **'+{count} weitere'**
  String disruptionMoreStops(int count);

  /// Betrifft Favoriten
  ///
  /// In de, this message translates to:
  /// **'Betrifft {names}'**
  String disruptionAffects(String names);

  /// Screenreader: Hinweis
  ///
  /// In de, this message translates to:
  /// **'Details zur Störung'**
  String get disruptionOpenHint;

  /// Leerzustand ohne Favoriten
  ///
  /// In de, this message translates to:
  /// **'Noch nichts zu beobachten'**
  String get disruptionsNoFavoritesTitle;

  /// Leerzustand ohne Favoriten
  ///
  /// In de, this message translates to:
  /// **'Speichere Haltestellen als Favoriten, dann meldet Övi hier Störungen auf deinen Wegen.'**
  String get disruptionsNoFavoritesMessage;

  /// Hinweis zur Datenlage
  ///
  /// In de, this message translates to:
  /// **'Övi zeigt Meldungen zu den nächsten Abfahrten an deinen Lieblingshaltestellen.'**
  String get disruptionsSourceHint;

  /// Laden
  ///
  /// In de, this message translates to:
  /// **'Övi schaut nach Störungen …'**
  String get disruptionsLoading;

  /// Screenreader: Zahl am Tab
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Störung} other{{count} Störungen}}'**
  String disruptionsBadge(int count);

  /// Status: behoben
  ///
  /// In de, this message translates to:
  /// **'Behoben'**
  String get disruptionResolved;

  /// Behoben: Untertitel
  ///
  /// In de, this message translates to:
  /// **'Övi fährt wieder ganz normal.'**
  String get disruptionResolvedMessage;

  /// Betraf Favoriten
  ///
  /// In de, this message translates to:
  /// **'Betraf {names}'**
  String disruptionAffected(String names);

  /// Knopf: ausblenden
  ///
  /// In de, this message translates to:
  /// **'Ausblenden'**
  String get disruptionDismiss;

  /// Filter-Chip: Richtungen wählen
  ///
  /// In de, this message translates to:
  /// **'Richtung'**
  String get filterDirections;

  /// Filter-Chip: Anzahl gewählter Richtungen
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Richtung} other{{count} Richtungen}}'**
  String filterDirectionsCount(int count);

  /// Titel: Richtungen wählen
  ///
  /// In de, this message translates to:
  /// **'In welche Richtung fährst du?'**
  String get directionSheetTitle;

  /// Hinweis: Richtungen wählen
  ///
  /// In de, this message translates to:
  /// **'Övi zeigt dann nur diese Abfahrten. Bei einem Favoriten gilt die Auswahl auch auf der Karte und im Widget.'**
  String get directionSheetHint;

  /// Richtung einer Linie
  ///
  /// In de, this message translates to:
  /// **'Richtung {destination}'**
  String directionTo(String destination);

  /// Weitere Ziele in derselben Richtung
  ///
  /// In de, this message translates to:
  /// **'auch: {destinations}'**
  String directionAlso(String destinations);

  /// Gewählte Richtung ohne aktuelle Abfahrt
  ///
  /// In de, this message translates to:
  /// **'Gerade keine Abfahrt'**
  String get directionNotNow;

  /// Knopf: Richtungsfilter aufheben
  ///
  /// In de, this message translates to:
  /// **'Alle Richtungen'**
  String get directionAll;

  /// Knopf: Auswahl schliessen
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get directionDone;

  /// Screenreader: Linie und Richtung
  ///
  /// In de, this message translates to:
  /// **'Linie {line} Richtung {destination}'**
  String directionSemantics(String line, String destination);

  /// Mehr: Eintrag Routinen
  ///
  /// In de, this message translates to:
  /// **'Pendel-Routinen'**
  String get moreRoutines;

  /// Mehr: Untertitel Routinen
  ///
  /// In de, this message translates to:
  /// **'Övi schaut für dich, ob alles pünktlich ist'**
  String get moreRoutinesSubtitle;

  /// Leerzustand Routinen
  ///
  /// In de, this message translates to:
  /// **'Noch keine Routine'**
  String get routinesEmptyTitle;

  /// Leerzustand Routinen: Erklärung
  ///
  /// In de, this message translates to:
  /// **'Öffne die Abfahrtstafel deiner Haltestelle, wähle die Richtung und tippe auf „Als Routine speichern“.'**
  String get routinesEmptyMessage;

  /// Knopf/Titel: neue Routine
  ///
  /// In de, this message translates to:
  /// **'Neue Routine'**
  String get routineNew;

  /// Titel: Routine bearbeiten
  ///
  /// In de, this message translates to:
  /// **'Routine bearbeiten'**
  String get routineEditTitle;

  /// Auswahl der Haltestelle
  ///
  /// In de, this message translates to:
  /// **'Für welche Haltestelle?'**
  String get routinePickStop;

  /// Knopf: Haltestelle suchen
  ///
  /// In de, this message translates to:
  /// **'Andere Haltestelle suchen'**
  String get routineSearchStop;

  /// Tafel: Routine anlegen
  ///
  /// In de, this message translates to:
  /// **'Als Routine speichern'**
  String get boardSaveRoutine;

  /// Feld: Name der Routine
  ///
  /// In de, this message translates to:
  /// **'Name (optional)'**
  String get routineNameLabel;

  /// Abschnitt: Wochentage
  ///
  /// In de, this message translates to:
  /// **'Wochentage'**
  String get routineDays;

  /// Abschnitt: Zeitfenster
  ///
  /// In de, this message translates to:
  /// **'Zeitfenster'**
  String get routineTime;

  /// Beginn
  ///
  /// In de, this message translates to:
  /// **'Ab {time}'**
  String routineFrom(String time);

  /// Ende
  ///
  /// In de, this message translates to:
  /// **'Bis {time}'**
  String routineUntil(String time);

  /// Fehler: Zeitfenster
  ///
  /// In de, this message translates to:
  /// **'Das Ende muss nach dem Beginn liegen.'**
  String get routineTimeInvalid;

  /// Fehler: keine Tage
  ///
  /// In de, this message translates to:
  /// **'Wähle mindestens einen Tag.'**
  String get routineDaysEmpty;

  /// Abschnitt: Filter
  ///
  /// In de, this message translates to:
  /// **'Linien und Richtungen'**
  String get routineDirections;

  /// Kein Filter
  ///
  /// In de, this message translates to:
  /// **'Alle Abfahrten'**
  String get routineAllDepartures;

  /// Knopf: Filter ändern
  ///
  /// In de, this message translates to:
  /// **'Ändern'**
  String get routineChange;

  /// Schalter: Benachrichtigungen
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigungen'**
  String get routineNotify;

  /// Untertitel Benachrichtigungen
  ///
  /// In de, this message translates to:
  /// **'Bei Ausfall, Gleiswechsel, Störung und Verspätung'**
  String get routineNotifySubtitle;

  /// Schwelle für Verspätungen
  ///
  /// In de, this message translates to:
  /// **'Verspätung melden ab {minutes} Min.'**
  String routineDelayThreshold(int minutes);

  /// Hinweis: gespeichert
  ///
  /// In de, this message translates to:
  /// **'Routine gespeichert'**
  String get routineSaved;

  /// Knopf: löschen
  ///
  /// In de, this message translates to:
  /// **'Routine löschen'**
  String get routineDelete;

  /// Hinweis: gelöscht
  ///
  /// In de, this message translates to:
  /// **'Routine gelöscht'**
  String get routineDeleted;

  /// Kurz: Werktage
  ///
  /// In de, this message translates to:
  /// **'Mo–Fr'**
  String get routineWorkdays;

  /// Kurz: alle Tage
  ///
  /// In de, this message translates to:
  /// **'Täglich'**
  String get routineEveryDay;

  /// Zusammenfassung
  ///
  /// In de, this message translates to:
  /// **'{days} · {from}–{until}'**
  String routineSummary(String days, String from, String until);

  /// Knopf: heute pausieren
  ///
  /// In de, this message translates to:
  /// **'Heute nicht'**
  String get routinePauseToday;

  /// Status: pausiert
  ///
  /// In de, this message translates to:
  /// **'Heute pausiert'**
  String get routinePausedToday;

  /// Knopf: Pause aufheben
  ///
  /// In de, this message translates to:
  /// **'Doch fahren'**
  String get routineResume;

  /// Status: bald
  ///
  /// In de, this message translates to:
  /// **'Gleich geht’s los · ab {time}'**
  String routineSoon(String time);

  /// Status: läuft
  ///
  /// In de, this message translates to:
  /// **'Unterwegs bis {time}'**
  String routineActive(String time);

  /// Ampel grün
  ///
  /// In de, this message translates to:
  /// **'Alles pünktlich'**
  String get routineLightGreen;

  /// Ampel gelb
  ///
  /// In de, this message translates to:
  /// **'Verspätung oder Änderung'**
  String get routineLightYellow;

  /// Ampel rot
  ///
  /// In de, this message translates to:
  /// **'Ausfall oder Störung'**
  String get routineLightRed;

  /// Ampel unbekannt
  ///
  /// In de, this message translates to:
  /// **'Keine passende Abfahrt'**
  String get routineLightUnknown;

  /// Heute: Überschrift Routinen
  ///
  /// In de, this message translates to:
  /// **'Deine Routinen'**
  String get routinesTodayTitle;

  /// Screenreader: Menü
  ///
  /// In de, this message translates to:
  /// **'Optionen für {name}'**
  String routineOptions(String name);

  /// Benachrichtigung: Fahrt
  ///
  /// In de, this message translates to:
  /// **'{line} nach {destination}, {time}'**
  String routineAlertTrip(String line, String destination, String time);

  /// Benachrichtigung: Ausfall
  ///
  /// In de, this message translates to:
  /// **'{trip} fällt aus.'**
  String routineAlertCancelled(String trip);

  /// Benachrichtigung: Verspätung
  ///
  /// In de, this message translates to:
  /// **'{trip}: {minutes} Min. später'**
  String routineAlertDelay(String trip, int minutes);

  /// Benachrichtigung: Gleiswechsel
  ///
  /// In de, this message translates to:
  /// **'{trip} fährt neu ab Gleis/Kante {quay}.'**
  String routineAlertQuay(String trip, String quay);

  /// Android: Beschreibung des Benachrichtigungskanals
  ///
  /// In de, this message translates to:
  /// **'Ausfälle, Verspätungen und Störungen deiner Routinen'**
  String get notificationChannelDescription;

  /// Hinweis: Benachrichtigungen verweigert
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigungen sind ausgeschaltet. Du kannst sie in den Systemeinstellungen erlauben – den Status siehst du trotzdem unter „Heute“.'**
  String get routineNotifyDenied;

  /// Onboarding: überspringen
  ///
  /// In de, this message translates to:
  /// **'Überspringen'**
  String get onboardingSkip;

  /// Onboarding: weiter
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get onboardingNext;

  /// Onboarding: fertig
  ///
  /// In de, this message translates to:
  /// **'Los geht’s'**
  String get onboardingDone;

  /// Screenreader: Fortschritt
  ///
  /// In de, this message translates to:
  /// **'Schritt {step} von {total}'**
  String onboardingStep(int step, int total);

  /// Onboarding 1: Titel
  ///
  /// In de, this message translates to:
  /// **'Hoi, ich bin Övi!'**
  String get onboardingWelcomeTitle;

  /// Onboarding 1: Text
  ///
  /// In de, this message translates to:
  /// **'Ich zeige dir die nächsten Abfahrten, warne bei Störungen und sage dir, ob dein Tram pünktlich ist. Ohne Konto, ohne Werbung, ohne Tracking.'**
  String get onboardingWelcomeMessage;

  /// Onboarding 2: Titel
  ///
  /// In de, this message translates to:
  /// **'Wo steigst du ein?'**
  String get onboardingStopTitle;

  /// Onboarding 2: Text
  ///
  /// In de, this message translates to:
  /// **'Speichere deine Haltestelle als Favorit. Dann siehst du ihre Abfahrten gleich auf „Heute“ und im Widget – auf Wunsch nur in deine Richtung.'**
  String get onboardingStopMessage;

  /// Onboarding 2: suchen
  ///
  /// In de, this message translates to:
  /// **'Haltestelle suchen'**
  String get onboardingSearch;

  /// Onboarding 2: in der Nähe
  ///
  /// In de, this message translates to:
  /// **'In der Nähe'**
  String get onboardingNearby;

  /// Onboarding 3: Titel
  ///
  /// In de, this message translates to:
  /// **'Övi passt auf dich auf'**
  String get onboardingRoutineTitle;

  /// Onboarding 3: Text
  ///
  /// In de, this message translates to:
  /// **'Lege eine Pendel-Routine an, z. B. Mo–Fr um 7:15 Richtung Bern. Övi meldet sich nur, wenn etwas nicht stimmt. Um Erlaubnis für Benachrichtigungen bitte ich erst, wenn du eine Routine speicherst.'**
  String get onboardingRoutineMessage;

  /// Schalter: Ruhezeit
  ///
  /// In de, this message translates to:
  /// **'Ruhezeit'**
  String get routineQuietTitle;

  /// Ruhezeit: Zeitraum
  ///
  /// In de, this message translates to:
  /// **'Keine Benachrichtigungen von {from} bis {until}'**
  String routineQuietSubtitle(String from, String until);

  /// Ruhezeit aus
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigungen zu jeder Zeit'**
  String get routineQuietOff;

  /// Knopf: Ruhezeit ändern
  ///
  /// In de, this message translates to:
  /// **'Zeiten ändern'**
  String get routineQuietChange;

  /// Überschrift Verantwortliche Person im Datenschutz
  ///
  /// In de, this message translates to:
  /// **'Verantwortlich'**
  String get privacyContactTitle;

  /// Land des Herausgebers
  ///
  /// In de, this message translates to:
  /// **'Schweiz'**
  String get privacyCountry;

  /// Knopf: vollständige Erklärung im Browser öffnen
  ///
  /// In de, this message translates to:
  /// **'Vollständige Datenschutzerklärung'**
  String get privacyFull;

  /// Knopf: Impressum im Browser öffnen
  ///
  /// In de, this message translates to:
  /// **'Impressum'**
  String get privacyImprint;

  /// Knopf: E-Mail an Herausgeber
  ///
  /// In de, this message translates to:
  /// **'E-Mail schreiben'**
  String get privacyMail;

  /// Hinweis, wenn kein Browser/Mailprogramm den Link öffnet
  ///
  /// In de, this message translates to:
  /// **'Link konnte nicht geöffnet werden: {url}'**
  String linkOpenFailed(String url);

  /// Umschalter Suchen: Haltestelle
  ///
  /// In de, this message translates to:
  /// **'Haltestelle'**
  String get searchModeStops;

  /// Umschalter Suchen: Verbindung
  ///
  /// In de, this message translates to:
  /// **'Verbindung'**
  String get searchModeJourney;

  /// Feld Start
  ///
  /// In de, this message translates to:
  /// **'Von'**
  String get journeyFrom;

  /// Feld Ziel
  ///
  /// In de, this message translates to:
  /// **'Nach'**
  String get journeyTo;

  /// Platzhalter Start
  ///
  /// In de, this message translates to:
  /// **'Start wählen'**
  String get journeyPickFrom;

  /// Platzhalter Ziel
  ///
  /// In de, this message translates to:
  /// **'Ziel wählen'**
  String get journeyPickTo;

  /// Knopf tauschen
  ///
  /// In de, this message translates to:
  /// **'Start und Ziel tauschen'**
  String get journeySwap;

  /// Ort: eigener Standort
  ///
  /// In de, this message translates to:
  /// **'Mein Standort'**
  String get journeyHere;

  /// Untertitel eigener Standort
  ///
  /// In de, this message translates to:
  /// **'Wird nur für diese Suche bestimmt, auf rund 100 m gerundet'**
  String get journeyHereHint;

  /// Überschrift im Ortswähler
  ///
  /// In de, this message translates to:
  /// **'Favoriten'**
  String get journeyFavorites;

  /// Überschrift im Ortswähler
  ///
  /// In de, this message translates to:
  /// **'Zuletzt gesucht'**
  String get journeyRecent;

  /// Zeit: jetzt
  ///
  /// In de, this message translates to:
  /// **'Jetzt'**
  String get journeyNow;

  /// Titel Zeitwahl
  ///
  /// In de, this message translates to:
  /// **'Wann?'**
  String get journeyTimeTitle;

  /// Zeitwahl: Abfahrt
  ///
  /// In de, this message translates to:
  /// **'Abfahrt'**
  String get journeyDeparture;

  /// Zeitwahl: Ankunft
  ///
  /// In de, this message translates to:
  /// **'Ankunft'**
  String get journeyArrival;

  /// Tag heute
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get journeyToday;

  /// Tag morgen
  ///
  /// In de, this message translates to:
  /// **'Morgen'**
  String get journeyTomorrow;

  /// Zeitwahl übernehmen
  ///
  /// In de, this message translates to:
  /// **'Übernehmen'**
  String get journeyApply;

  /// Leerzustand Verbindung
  ///
  /// In de, this message translates to:
  /// **'Wohin geht’s?'**
  String get journeyIdleTitle;

  /// Leerzustand Verbindung: Text
  ///
  /// In de, this message translates to:
  /// **'Wähle Start und Ziel – Övi sucht dir die besten Verbindungen.'**
  String get journeyIdleMessage;

  /// Hinweis gleiche Orte
  ///
  /// In de, this message translates to:
  /// **'Start und Ziel sind gleich.'**
  String get journeySame;

  /// Keine Treffer: Titel
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung gefunden'**
  String get journeyNoneTitle;

  /// Keine Treffer: Text
  ///
  /// In de, this message translates to:
  /// **'Versuch es mit einer anderen Zeit oder Haltestelle.'**
  String get journeyNoneMessage;

  /// Laden
  ///
  /// In de, this message translates to:
  /// **'Övi sucht Verbindungen …'**
  String get journeyLoading;

  /// Knopf spätere
  ///
  /// In de, this message translates to:
  /// **'Spätere Verbindungen'**
  String get journeyLater;

  /// Hinweis Störung
  ///
  /// In de, this message translates to:
  /// **'Störung auf dieser Verbindung'**
  String get journeyDisrupted;

  /// Hinweis Ausfall
  ///
  /// In de, this message translates to:
  /// **'Ein Teil fällt aus'**
  String get journeyBroken;

  /// Titel Detail
  ///
  /// In de, this message translates to:
  /// **'Deine Verbindung'**
  String get journeyDetailTitle;

  /// Knopf Routine
  ///
  /// In de, this message translates to:
  /// **'Als Routine speichern'**
  String get journeySaveRoutine;

  /// Standort fehlt: Titel
  ///
  /// In de, this message translates to:
  /// **'Övi findet dich nicht'**
  String get journeyLocationTitle;

  /// Standort fehlt: Text
  ///
  /// In de, this message translates to:
  /// **'Ohne Standort braucht Övi eine Haltestelle als Start. Du kannst den Zugriff in den Einstellungen erlauben.'**
  String get journeyLocationMessage;

  /// Zeit: Abfahrt ab
  ///
  /// In de, this message translates to:
  /// **'Ab {time}'**
  String journeyDepartAt(String time);

  /// Zeit: Ankunft bis
  ///
  /// In de, this message translates to:
  /// **'An {time}'**
  String journeyArriveAt(String time);

  /// Dauer kurz
  ///
  /// In de, this message translates to:
  /// **'{minutes} Min.'**
  String journeyMinutes(int minutes);

  /// Dauer lang
  ///
  /// In de, this message translates to:
  /// **'{hours} Std. {minutes} Min.'**
  String journeyHoursMinutes(int hours, int minutes);

  /// Umstiege
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{direkt} =1{1 Umstieg} other{{count} Umstiege}}'**
  String journeyTransfers(int count);

  /// Fussweg
  ///
  /// In de, this message translates to:
  /// **'{minutes} Min. zu Fuss'**
  String journeyWalk(int minutes);

  /// Richtung einer Fahrt
  ///
  /// In de, this message translates to:
  /// **'Richtung {destination}'**
  String journeyDirection(String destination);

  /// Screenreader: Verbindung
  ///
  /// In de, this message translates to:
  /// **'Ab {departure}, an {arrival}, {duration}, {transfers}'**
  String journeySummary(
    String departure,
    String arrival,
    String duration,
    String transfers,
  );

  /// Name einer Routine aus einer Verbindung
  ///
  /// In de, this message translates to:
  /// **'Nach {destination}'**
  String journeyRoutineName(String destination);

  /// Titel schweizweite Störungen
  ///
  /// In de, this message translates to:
  /// **'Ganze Schweiz'**
  String get disruptionsSwissTitle;

  /// Filterfeld
  ///
  /// In de, this message translates to:
  /// **'Nach Linie oder Haltestelle filtern'**
  String get disruptionsSwissFilter;

  /// Quellenhinweis
  ///
  /// In de, this message translates to:
  /// **'Quelle: Ereignisinformationen öV Schweiz (SIRI-SX), etwa alle 5 Minuten aktualisiert.'**
  String get disruptionsSwissSource;

  /// Feed aus: Titel
  ///
  /// In de, this message translates to:
  /// **'Störungsdienst gerade nicht verfügbar'**
  String get disruptionsSwissUnavailableTitle;

  /// Feed aus: Text
  ///
  /// In de, this message translates to:
  /// **'Die Meldungen an deinen Lieblingshaltestellen siehst du trotzdem.'**
  String get disruptionsSwissUnavailableMessage;

  /// Filter ohne Treffer
  ///
  /// In de, this message translates to:
  /// **'Keine passende Meldung'**
  String get disruptionsSwissNoMatch;

  /// Anzahl schweizweit
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Gerade keine Meldungen} =1{1 Meldung} other{{count} Meldungen}}'**
  String disruptionsSwissCount(int count);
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
