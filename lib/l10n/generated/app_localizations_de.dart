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
  String get morePrivacySubtitle => 'Kein Konto, kein Tracking, Impressum';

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
      'Övi braucht kein Konto und sammelt keine Nutzungsdaten. Favoriten, Suchverlauf, Einstellungen und zwischengespeicherte Abfahrten bleiben nur auf diesem Gerät. Für Fahrplanabfragen werden Suchbegriffe, Haltestellen-Kennungen sowie Start und Ziel einer Verbindung an opentransportdata.swiss übermittelt, diese Anfragen laufen über den Övi-Server bei Infomaniak in der Schweiz. Er sieht deine IP-Adresse nur kurz für das Limit je Gerät und speichert weder sie noch die Anfragen; opentransportdata.swiss und Open-Meteo sehen nur den Server. Den Standort nutzt Övi nur, wenn du «In der Nähe» öffnest oder bei einer Verbindung «Mein Standort» wählst und es erlaubst, und nur, solange die App offen ist. Er wird vor dem Senden auf rund 100 m gerundet und nie gespeichert. Für das Wetter der Övi-Welt fragt Övi höchstens stündlich Open-Meteo nach dem Wetter bei deiner ersten Lieblingshaltestelle, auf rund 1 km gerundet. Das lässt sich unter Darstellung ausschalten. Pendel-Routinen (Haltestelle, Richtungen, Tage, Zeitfenster) bleiben ebenfalls nur auf diesem Gerät. Damit Övi dich warnen kann, fragt die App im Hintergrund nur ab 30 Minuten vor bis zum Ende eines Zeitfensters die Abfahrten dieser Haltestelle ab, höchstens etwa alle 5 Minuten. Benachrichtigungen entstehen auf dem Gerät, es gibt keinen Push-Dienst.';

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
      'Ohne Favoriten oder ausgeschaltet folgt das Wetter der Jahreszeit. Zum Ausprobieren kannst du hier jedes Wetter wählen – bis zum nächsten Start der App.';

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

  @override
  String get searchHint => 'Haltestelle suchen';

  @override
  String get searchClear => 'Eingabe löschen';

  @override
  String get searchRecentTitle => 'Zuletzt gesucht';

  @override
  String get searchRecentClear => 'Verlauf löschen';

  @override
  String get searchIdleTitle => 'Wohin geht’s?';

  @override
  String get searchIdleMessage =>
      'Tippe den Namen einer Haltestelle ein – Övi hält Ausschau.';

  @override
  String get searchLoading => 'Övi hält Ausschau …';

  @override
  String get searchNoResultsTitle => 'Nichts gefunden';

  @override
  String searchNoResultsMessage(String query) {
    return 'Zu «$query» kennt Övi keine Haltestelle. Vielleicht ein Tippfehler?';
  }

  @override
  String get favoriteAdd => 'Als Favorit speichern';

  @override
  String get favoriteRemove => 'Favorit entfernen';

  @override
  String favoriteAdded(String name) {
    return '$name ist jetzt ein Favorit';
  }

  @override
  String favoriteRemoved(String name) {
    return '$name entfernt';
  }

  @override
  String get undo => 'Rückgängig';

  @override
  String get favoritesTitle => 'Meine Haltestellen';

  @override
  String get favoriteEdit => 'Bearbeiten';

  @override
  String get favoriteEditTitle => 'Favorit bearbeiten';

  @override
  String get favoriteNameLabel => 'Eigener Name';

  @override
  String get favoriteIconLabel => 'Symbol';

  @override
  String get favoriteNoIcon => 'Ohne';

  @override
  String favoriteOptions(String name) {
    return 'Optionen für $name';
  }

  @override
  String get favoriteMoveUp => 'Nach oben';

  @override
  String get favoriteMoveDown => 'Nach unten';

  @override
  String get favoriteAllDepartures => 'Alle Abfahrten';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get retry => 'Nochmals versuchen';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get boardLoading => 'Övi holt die Abfahrten …';

  @override
  String boardUpdatedAt(String time) {
    return 'Stand $time';
  }

  @override
  String boardOfflineBanner(String time) {
    return 'Keine Verbindung – das ist der Stand von $time.';
  }

  @override
  String get boardEmptyTitle => 'Gerade fährt hier nichts';

  @override
  String get boardEmptyMessage =>
      'Övi macht ein Nickerchen. Schau später nochmals vorbei.';

  @override
  String get boardFilteredEmpty => 'Mit diesem Filter fährt gerade nichts.';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterReset => 'Filter zurücksetzen';

  @override
  String get failureOfflineTitle => 'Funkloch';

  @override
  String get failureOfflineMessage =>
      'Övi steckt im Funkloch. Prüfe deine Verbindung.';

  @override
  String get failureRateLimitedTitle => 'Kurz verschnaufen';

  @override
  String get failureRateLimitedMessage =>
      'Gerade fragen sehr viele nach. Versuch es in einer Minute nochmals.';

  @override
  String get failureUnauthorizedTitle => 'Kein Zugang';

  @override
  String get failureUnauthorizedMessage =>
      'Der Zugang zum Fahrplan klemmt. Ein App-Update behebt das.';

  @override
  String get failureServiceTitle => 'Fahrplan gestört';

  @override
  String get failureServiceMessage =>
      'Der Fahrplandienst hat gerade Mühe. Versuch es gleich nochmals.';

  @override
  String get failureInvalidTitle => 'Unerwartete Antwort';

  @override
  String get failureInvalidMessage =>
      'Övi versteht die Antwort des Fahrplans nicht.';

  @override
  String get failureUnknownTitle => 'Övi hat sich verfahren';

  @override
  String get failureUnknownMessage =>
      'Da lief etwas schief. Versuch es nochmals.';

  @override
  String get departureNow => 'jetzt';

  @override
  String departureInMinutes(int minutes) {
    return 'in $minutes′';
  }

  @override
  String get departureCancelled => 'Fällt aus';

  @override
  String departureDelay(int minutes) {
    return '+$minutes′';
  }

  @override
  String departureQuay(String quay) {
    return 'Gl. $quay';
  }

  @override
  String departureEdge(String quay) {
    return 'Kante $quay';
  }

  @override
  String get departureQuayChanged => 'Gleisänderung';

  @override
  String get departureDisruption => 'Störung';

  @override
  String departureSemantics(String mode, String line, String destination) {
    return '$mode $line nach $destination';
  }

  @override
  String departureInMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'in $minutes Minuten',
      one: 'in 1 Minute',
    );
    return '$_temp0';
  }

  @override
  String departureAtLong(String time) {
    return 'um $time';
  }

  @override
  String departureDelayLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes Minuten später',
      one: '1 Minute später',
    );
    return '$_temp0';
  }

  @override
  String departureQuayChangedLong(String quay) {
    return 'Gleisänderung, neu $quay';
  }

  @override
  String get modeTrain => 'Zug';

  @override
  String get modeSbahn => 'S-Bahn';

  @override
  String get modeTram => 'Tram';

  @override
  String get modeBus => 'Bus';

  @override
  String get modeShip => 'Schiff';

  @override
  String get modeCablecar => 'Luftseilbahn';

  @override
  String get modeFunicular => 'Standseilbahn';

  @override
  String get modeCogwheel => 'Zahnradbahn';

  @override
  String get modeMetro => 'Metro';

  @override
  String get modeOther => 'Anderes';

  @override
  String get demoBanner =>
      'Demo-Fahrplan: Övi zeigt erfundene Abfahrten, weil dieser Version der Zugang zur Fahrplan-API fehlt.';

  @override
  String get nearbyTitle => 'In der Nähe';

  @override
  String get nearbyEntrySubtitle => 'Haltestellen rund um dich';

  @override
  String get nearbyIntroTitle => 'Was fährt hier in der Nähe?';

  @override
  String get nearbyIntroMessage =>
      'Dafür braucht Övi deinen Standort – nur jetzt und nur, solange die App offen ist. Er wird auf rund 100 m gerundet, bevor er an den Fahrplan geht, und nirgends gespeichert.';

  @override
  String get nearbyIntroAllow => 'Standort verwenden';

  @override
  String get nearbyLocating => 'Övi schaut sich um …';

  @override
  String get nearbyEmptyTitle => 'Weit und breit keine Haltestelle';

  @override
  String get nearbyEmptyMessage =>
      'Auch im Umkreis von 5 km hat Övi nichts gefunden. Suche die Haltestelle lieber mit Namen.';

  @override
  String get nearbyDeniedTitle => 'Kein Standort, kein Radar';

  @override
  String get nearbyDeniedMessage =>
      'Ohne deine Erlaubnis findet Övi keine Haltestellen in der Nähe. Die Suche per Name funktioniert natürlich trotzdem.';

  @override
  String get nearbyDeniedForeverMessage =>
      'Der Standortzugriff ist ausgeschaltet. Du kannst ihn in den Einstellungen erlauben – am besten «nur während der Nutzung».';

  @override
  String get nearbyAskAgain => 'Nochmals fragen';

  @override
  String get nearbyOpenSettings => 'Einstellungen öffnen';

  @override
  String get nearbyServiceOffTitle => 'Standortdienste sind aus';

  @override
  String get nearbyServiceOffMessage =>
      'Schalte die Standortdienste ein und versuch es nochmals.';

  @override
  String get nearbyUnavailableTitle => 'Övi findet dich nicht';

  @override
  String get nearbyUnavailableMessage =>
      'Dein Standort liess sich gerade nicht bestimmen. Unter freiem Himmel klappt es oft besser.';

  @override
  String get nearbyApproximate =>
      'Nur ungefährer Standort: Die Entfernungen können daneben liegen.';

  @override
  String nearbyDistanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String nearbyDistanceKm(double km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return '$kmString km';
  }

  @override
  String nearbyWalk(int minutes) {
    return '$minutes Min. zu Fuss';
  }

  @override
  String nearbyStopSemantics(String name, String distance, String walk) {
    return '$name, $distance entfernt, $walk';
  }

  @override
  String nearbyRadarSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Radar: $count Haltestellen in der Nähe',
      one: 'Radar: 1 Haltestelle in der Nähe',
      zero: 'Radar: keine Haltestelle gefunden',
    );
    return '$_temp0';
  }

  @override
  String weatherTemperature(int temp) {
    return '$temp°';
  }

  @override
  String weatherBadgeSemantics(String condition, int temp, String place) {
    return 'Wetter bei $place: $condition, $temp Grad';
  }

  @override
  String weatherBadgeSemanticsNoTemp(String condition, String place) {
    return 'Wetter bei $place: $condition';
  }

  @override
  String get appearanceLiveWeather => 'Echtes Wetter';

  @override
  String get appearanceLiveWeatherHint =>
      'Stündlich für deine erste Lieblingshaltestelle, auf rund 1 km gerundet.';

  @override
  String get aboutWeatherSource =>
      'Wetterdaten: Open-Meteo.com (CC BY 4.0), mit Modellen von MeteoSchweiz';

  @override
  String get disruptionActive => 'Gilt jetzt';

  @override
  String disruptionActiveUntil(String when) {
    return 'Gilt jetzt · bis $when';
  }

  @override
  String disruptionPlannedFrom(String when) {
    return 'Geplant ab $when';
  }

  @override
  String disruptionToday(String time) {
    return 'heute $time';
  }

  @override
  String disruptionTomorrow(String time) {
    return 'morgen $time';
  }

  @override
  String get disruptionCauseConstruction => 'Bauarbeiten';

  @override
  String get disruptionCauseWeather => 'Wetter';

  @override
  String get disruptionCauseTechnical => 'Technische Störung';

  @override
  String get disruptionCauseAccident => 'Unfall';

  @override
  String get disruptionCauseEvent => 'Veranstaltung';

  @override
  String get disruptionCauseOther => 'Störung';

  @override
  String get disruptionPlanned => 'Geplant';

  @override
  String get disruptionUnplanned => 'Unvorhergesehen';

  @override
  String get disruptionReason => 'Grund';

  @override
  String get disruptionConsequence => 'Was heisst das?';

  @override
  String get disruptionRecommendation => 'Empfehlung';

  @override
  String get disruptionDescription => 'Details';

  @override
  String get disruptionDuration => 'Dauer';

  @override
  String get disruptionLines => 'Betroffene Linien';

  @override
  String get disruptionStops => 'Betroffene Haltestellen';

  @override
  String disruptionMoreStops(int count) {
    return '+$count weitere';
  }

  @override
  String disruptionAffects(String names) {
    return 'Betrifft $names';
  }

  @override
  String get disruptionOpenHint => 'Details zur Störung';

  @override
  String get disruptionsNoFavoritesTitle => 'Noch nichts zu beobachten';

  @override
  String get disruptionsNoFavoritesMessage =>
      'Speichere Haltestellen als Favoriten, dann meldet Övi hier Störungen auf deinen Wegen.';

  @override
  String get disruptionsSourceHint =>
      'Övi zeigt Meldungen zu den nächsten Abfahrten an deinen Lieblingshaltestellen.';

  @override
  String get disruptionsLoading => 'Övi schaut nach Störungen …';

  @override
  String disruptionsBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Störungen',
      one: '1 Störung',
    );
    return '$_temp0';
  }

  @override
  String get disruptionResolved => 'Behoben';

  @override
  String get disruptionResolvedMessage => 'Övi fährt wieder ganz normal.';

  @override
  String disruptionAffected(String names) {
    return 'Betraf $names';
  }

  @override
  String get disruptionDismiss => 'Ausblenden';

  @override
  String get filterDirections => 'Richtung';

  @override
  String filterDirectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Richtungen',
      one: '1 Richtung',
    );
    return '$_temp0';
  }

  @override
  String get directionSheetTitle => 'In welche Richtung fährst du?';

  @override
  String get directionSheetHint =>
      'Övi zeigt dann nur diese Abfahrten. Bei einem Favoriten gilt die Auswahl auch auf der Karte und im Widget.';

  @override
  String directionTo(String destination) {
    return 'Richtung $destination';
  }

  @override
  String directionAlso(String destinations) {
    return 'auch: $destinations';
  }

  @override
  String get directionNotNow => 'Gerade keine Abfahrt';

  @override
  String get directionAll => 'Alle Richtungen';

  @override
  String get directionDone => 'Fertig';

  @override
  String directionSemantics(String line, String destination) {
    return 'Linie $line Richtung $destination';
  }

  @override
  String get moreRoutines => 'Pendel-Routinen';

  @override
  String get moreRoutinesSubtitle =>
      'Övi schaut für dich, ob alles pünktlich ist';

  @override
  String get routinesEmptyTitle => 'Noch keine Routine';

  @override
  String get routinesEmptyMessage =>
      'Öffne die Abfahrtstafel deiner Haltestelle, wähle die Richtung und tippe auf „Als Routine speichern“.';

  @override
  String get routineNew => 'Neue Routine';

  @override
  String get routineEditTitle => 'Routine bearbeiten';

  @override
  String get routinePickStop => 'Für welche Haltestelle?';

  @override
  String get routineSearchStop => 'Andere Haltestelle suchen';

  @override
  String get boardSaveRoutine => 'Als Routine speichern';

  @override
  String get routineNameLabel => 'Name (optional)';

  @override
  String get routineDays => 'Wochentage';

  @override
  String get routineTime => 'Zeitfenster';

  @override
  String routineFrom(String time) {
    return 'Ab $time';
  }

  @override
  String routineUntil(String time) {
    return 'Bis $time';
  }

  @override
  String get routineTimeInvalid => 'Das Ende muss nach dem Beginn liegen.';

  @override
  String get routineDaysEmpty => 'Wähle mindestens einen Tag.';

  @override
  String get routineDirections => 'Linien und Richtungen';

  @override
  String get routineAllDepartures => 'Alle Abfahrten';

  @override
  String get routineChange => 'Ändern';

  @override
  String get routineNotify => 'Benachrichtigungen';

  @override
  String get routineNotifySubtitle =>
      'Bei Ausfall, Gleiswechsel, Störung und Verspätung';

  @override
  String routineDelayThreshold(int minutes) {
    return 'Verspätung melden ab $minutes Min.';
  }

  @override
  String get routineSaved => 'Routine gespeichert';

  @override
  String get routineDelete => 'Routine löschen';

  @override
  String get routineDeleted => 'Routine gelöscht';

  @override
  String get routineWorkdays => 'Mo–Fr';

  @override
  String get routineEveryDay => 'Täglich';

  @override
  String routineSummary(String days, String from, String until) {
    return '$days · $from–$until';
  }

  @override
  String get routinePauseToday => 'Heute nicht';

  @override
  String get routinePausedToday => 'Heute pausiert';

  @override
  String get routineResume => 'Doch fahren';

  @override
  String routineSoon(String time) {
    return 'Gleich geht’s los · ab $time';
  }

  @override
  String routineActive(String time) {
    return 'Unterwegs bis $time';
  }

  @override
  String get routineLightGreen => 'Alles pünktlich';

  @override
  String get routineLightYellow => 'Verspätung oder Änderung';

  @override
  String get routineLightRed => 'Ausfall oder Störung';

  @override
  String get routineLightUnknown => 'Keine passende Abfahrt';

  @override
  String get routinesTodayTitle => 'Deine Routinen';

  @override
  String routineOptions(String name) {
    return 'Optionen für $name';
  }

  @override
  String routineAlertTrip(String line, String destination, String time) {
    return '$line nach $destination, $time';
  }

  @override
  String routineAlertCancelled(String trip) {
    return '$trip fällt aus.';
  }

  @override
  String routineAlertDelay(String trip, int minutes) {
    return '$trip: $minutes Min. später';
  }

  @override
  String routineAlertQuay(String trip, String quay) {
    return '$trip fährt neu ab Gleis/Kante $quay.';
  }

  @override
  String get notificationChannelDescription =>
      'Ausfälle, Verspätungen und Störungen deiner Routinen';

  @override
  String get routineNotifyDenied =>
      'Benachrichtigungen sind ausgeschaltet. Du kannst sie in den Systemeinstellungen erlauben – den Status siehst du trotzdem unter „Heute“.';

  @override
  String get onboardingSkip => 'Überspringen';

  @override
  String get onboardingNext => 'Weiter';

  @override
  String get onboardingDone => 'Los geht’s';

  @override
  String onboardingStep(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Hoi, ich bin Övi!';

  @override
  String get onboardingWelcomeMessage =>
      'Ich zeige dir die nächsten Abfahrten, warne bei Störungen und sage dir, ob dein Tram pünktlich ist. Ohne Konto, ohne Werbung, ohne Tracking.';

  @override
  String get onboardingStopTitle => 'Wo steigst du ein?';

  @override
  String get onboardingStopMessage =>
      'Speichere deine Haltestelle als Favorit. Dann siehst du ihre Abfahrten gleich auf „Heute“ und im Widget – auf Wunsch nur in deine Richtung.';

  @override
  String get onboardingSearch => 'Haltestelle suchen';

  @override
  String get onboardingNearby => 'In der Nähe';

  @override
  String get onboardingRoutineTitle => 'Övi passt auf dich auf';

  @override
  String get onboardingRoutineMessage =>
      'Lege eine Pendel-Routine an, z. B. Mo–Fr um 7:15 Richtung Bern. Övi meldet sich nur, wenn etwas nicht stimmt. Um Erlaubnis für Benachrichtigungen bitte ich erst, wenn du eine Routine speicherst.';

  @override
  String get routineQuietTitle => 'Ruhezeit';

  @override
  String routineQuietSubtitle(String from, String until) {
    return 'Keine Benachrichtigungen von $from bis $until';
  }

  @override
  String get routineQuietOff => 'Benachrichtigungen zu jeder Zeit';

  @override
  String get routineQuietChange => 'Zeiten ändern';

  @override
  String get privacyContactTitle => 'Verantwortlich';

  @override
  String get privacyCountry => 'Schweiz';

  @override
  String get privacyFull => 'Vollständige Datenschutzerklärung';

  @override
  String get privacyImprint => 'Impressum';

  @override
  String get privacyMail => 'E-Mail schreiben';

  @override
  String linkOpenFailed(String url) {
    return 'Link konnte nicht geöffnet werden: $url';
  }

  @override
  String get searchModeStops => 'Haltestelle';

  @override
  String get searchModeJourney => 'Verbindung';

  @override
  String get journeyFrom => 'Von';

  @override
  String get journeyTo => 'Nach';

  @override
  String get journeyPickFrom => 'Start wählen';

  @override
  String get journeyPickTo => 'Ziel wählen';

  @override
  String get journeySwap => 'Start und Ziel tauschen';

  @override
  String get journeyHere => 'Mein Standort';

  @override
  String get journeyHereHint =>
      'Wird nur für diese Suche bestimmt, auf rund 100 m gerundet';

  @override
  String get journeyFavorites => 'Favoriten';

  @override
  String get journeyRecent => 'Zuletzt gesucht';

  @override
  String get journeyNow => 'Jetzt';

  @override
  String get journeyTimeTitle => 'Wann?';

  @override
  String get journeyDeparture => 'Abfahrt';

  @override
  String get journeyArrival => 'Ankunft';

  @override
  String get journeyToday => 'Heute';

  @override
  String get journeyTomorrow => 'Morgen';

  @override
  String get journeyApply => 'Übernehmen';

  @override
  String get journeyIdleTitle => 'Wohin geht’s?';

  @override
  String get journeyIdleMessage =>
      'Wähle Start und Ziel – Övi sucht dir die besten Verbindungen.';

  @override
  String get journeySame => 'Start und Ziel sind gleich.';

  @override
  String get journeyNoneTitle => 'Keine Verbindung gefunden';

  @override
  String get journeyNoneMessage =>
      'Versuch es mit einer anderen Zeit oder Haltestelle.';

  @override
  String get journeyLoading => 'Övi sucht Verbindungen …';

  @override
  String get journeyLater => 'Spätere Verbindungen';

  @override
  String get journeyDisrupted => 'Störung auf dieser Verbindung';

  @override
  String get journeyBroken => 'Ein Teil fällt aus';

  @override
  String get journeyDetailTitle => 'Deine Verbindung';

  @override
  String get journeySaveRoutine => 'Als Routine speichern';

  @override
  String get journeyLocationTitle => 'Övi findet dich nicht';

  @override
  String get journeyLocationMessage =>
      'Ohne Standort braucht Övi eine Haltestelle als Start. Du kannst den Zugriff in den Einstellungen erlauben.';

  @override
  String journeyDepartAt(String time) {
    return 'Ab $time';
  }

  @override
  String journeyArriveAt(String time) {
    return 'An $time';
  }

  @override
  String journeyMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String journeyHoursMinutes(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String journeyTransfers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Umstiege',
      one: '1 Umstieg',
      zero: 'direkt',
    );
    return '$_temp0';
  }

  @override
  String journeyWalk(int minutes) {
    return '$minutes Min. zu Fuss';
  }

  @override
  String journeyDirection(String destination) {
    return 'Richtung $destination';
  }

  @override
  String journeySummary(
    String departure,
    String arrival,
    String duration,
    String transfers,
  ) {
    return 'Ab $departure, an $arrival, $duration, $transfers';
  }

  @override
  String journeyRoutineName(String destination) {
    return 'Nach $destination';
  }

  @override
  String get disruptionsSwissTitle => 'Ganze Schweiz';

  @override
  String get disruptionsSwissFilter => 'Nach Linie oder Haltestelle filtern';

  @override
  String get disruptionsSwissSource =>
      'Quelle: Ereignisinformationen öV Schweiz (SIRI-SX), etwa alle 5 Minuten aktualisiert.';

  @override
  String get disruptionsSwissUnavailableTitle =>
      'Störungsdienst gerade nicht verfügbar';

  @override
  String get disruptionsSwissUnavailableMessage =>
      'Die Meldungen an deinen Lieblingshaltestellen siehst du trotzdem.';

  @override
  String get disruptionsSwissNoMatch => 'Keine passende Meldung';

  @override
  String disruptionsSwissCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Meldungen',
      one: '1 Meldung',
      zero: 'Gerade keine Meldungen',
    );
    return '$_temp0';
  }
}
