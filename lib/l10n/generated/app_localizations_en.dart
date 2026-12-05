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
  String get morePrivacySubtitle => 'No account, no tracking, legal notice';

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
      'Övi needs no account and collects no usage data. Favourites, search history, settings and cached departures stay on this device only. For timetable requests, search terms and stop identifiers are sent to opentransportdata.swiss; these requests go through the Övi server at Infomaniak in Switzerland. It only sees your IP address briefly for the per-device limit and stores neither it nor the requests; opentransportdata.swiss and Open-Meteo only see the server. Övi only uses your location when you open “Nearby” or choose “My location” for a journey and allow it, and only while the app is open. It is rounded to about 100 m before sending and never stored. For the weather in Övi’s world, Övi asks Open-Meteo at most once an hour for the weather at your first favourite stop, rounded to about 1 km. You can turn this off under Appearance. Commute routines (stop, directions, days, time window) also stay on this device only. To warn you, the app checks that stop’s departures in the background only from 30 minutes before until the end of a time window, at most about every 5 minutes. Notifications are created on the device; there is no push service.';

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
      'Without favourites or when off, the weather follows the season. To try it out, pick any weather here – until the app restarts.';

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

  @override
  String get searchHint => 'Search for a stop';

  @override
  String get searchClear => 'Clear';

  @override
  String get searchRecentTitle => 'Recently searched';

  @override
  String get searchRecentClear => 'Clear history';

  @override
  String get searchIdleTitle => 'Where to?';

  @override
  String get searchIdleMessage =>
      'Type the name of a stop – Övi keeps a lookout.';

  @override
  String get searchLoading => 'Övi is looking …';

  @override
  String get searchNoResultsTitle => 'Nothing found';

  @override
  String searchNoResultsMessage(String query) {
    return 'Övi doesn’t know a stop called “$query”. Maybe a typo?';
  }

  @override
  String get favoriteAdd => 'Save as favourite';

  @override
  String get favoriteRemove => 'Remove favourite';

  @override
  String favoriteAdded(String name) {
    return '$name is now a favourite';
  }

  @override
  String favoriteRemoved(String name) {
    return '$name removed';
  }

  @override
  String get undo => 'Undo';

  @override
  String get favoritesTitle => 'My stops';

  @override
  String get favoriteEdit => 'Edit';

  @override
  String get favoriteEditTitle => 'Edit favourite';

  @override
  String get favoriteNameLabel => 'Custom name';

  @override
  String get favoriteIconLabel => 'Icon';

  @override
  String get favoriteNoIcon => 'None';

  @override
  String favoriteOptions(String name) {
    return 'Options for $name';
  }

  @override
  String get favoriteMoveUp => 'Move up';

  @override
  String get favoriteMoveDown => 'Move down';

  @override
  String get favoriteAllDepartures => 'All departures';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Try again';

  @override
  String get refresh => 'Refresh';

  @override
  String get boardLoading => 'Övi is fetching departures …';

  @override
  String boardUpdatedAt(String time) {
    return 'As of $time';
  }

  @override
  String boardOfflineBanner(String time) {
    return 'No connection – this is the state as of $time.';
  }

  @override
  String get boardEmptyTitle => 'Nothing leaving right now';

  @override
  String get boardEmptyMessage => 'Övi is taking a nap. Check back later.';

  @override
  String get boardFilteredEmpty => 'Nothing leaves with this filter.';

  @override
  String get filterAll => 'All';

  @override
  String get filterReset => 'Reset filter';

  @override
  String get failureOfflineTitle => 'No signal';

  @override
  String get failureOfflineMessage =>
      'Övi is stuck in a dead zone. Check your connection.';

  @override
  String get failureRateLimitedTitle => 'Catching breath';

  @override
  String get failureRateLimitedMessage =>
      'Lots of requests right now. Try again in a minute.';

  @override
  String get failureUnauthorizedTitle => 'No access';

  @override
  String get failureUnauthorizedMessage =>
      'Access to the timetable is stuck. An app update will fix it.';

  @override
  String get failureServiceTitle => 'Timetable unavailable';

  @override
  String get failureServiceMessage =>
      'The timetable service is struggling. Try again shortly.';

  @override
  String get failureInvalidTitle => 'Unexpected answer';

  @override
  String get failureInvalidMessage =>
      'Övi doesn’t understand the timetable’s answer.';

  @override
  String get failureUnknownTitle => 'Övi took a wrong turn';

  @override
  String get failureUnknownMessage => 'Something went wrong. Please try again.';

  @override
  String get departureNow => 'now';

  @override
  String departureInMinutes(int minutes) {
    return 'in $minutes′';
  }

  @override
  String get departureCancelled => 'Cancelled';

  @override
  String departureDelay(int minutes) {
    return '+$minutes′';
  }

  @override
  String departureQuay(String quay) {
    return 'Pl. $quay';
  }

  @override
  String departureEdge(String quay) {
    return 'Stand $quay';
  }

  @override
  String get departureQuayChanged => 'Platform change';

  @override
  String get departureDisruption => 'Disruption';

  @override
  String departureSemantics(String mode, String line, String destination) {
    return '$mode $line to $destination';
  }

  @override
  String departureInMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'in $minutes minutes',
      one: 'in 1 minute',
    );
    return '$_temp0';
  }

  @override
  String departureAtLong(String time) {
    return 'at $time';
  }

  @override
  String departureDelayLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes late',
      one: '1 minute late',
    );
    return '$_temp0';
  }

  @override
  String departureQuayChangedLong(String quay) {
    return 'Platform change, now $quay';
  }

  @override
  String get modeTrain => 'Train';

  @override
  String get modeSbahn => 'S-Bahn';

  @override
  String get modeTram => 'Tram';

  @override
  String get modeBus => 'Bus';

  @override
  String get modeShip => 'Boat';

  @override
  String get modeCablecar => 'Cable car';

  @override
  String get modeFunicular => 'Funicular';

  @override
  String get modeCogwheel => 'Cog railway';

  @override
  String get modeMetro => 'Metro';

  @override
  String get modeOther => 'Other';

  @override
  String get demoBanner =>
      'Demo timetable: Övi shows made-up departures because this build has no access to the timetable API.';

  @override
  String get nearbyTitle => 'Nearby';

  @override
  String get nearbyEntrySubtitle => 'Stops around you';

  @override
  String get nearbyIntroTitle => 'What’s leaving near you?';

  @override
  String get nearbyIntroMessage =>
      'For this, Övi needs your location – only now and only while the app is open. It is rounded to about 100 m before it goes to the timetable, and it is never stored.';

  @override
  String get nearbyIntroAllow => 'Use my location';

  @override
  String get nearbyLocating => 'Övi is looking around …';

  @override
  String get nearbyEmptyTitle => 'No stop for miles';

  @override
  String get nearbyEmptyMessage =>
      'Övi found nothing within 5 km either. Try searching for the stop by name.';

  @override
  String get nearbyDeniedTitle => 'No location, no radar';

  @override
  String get nearbyDeniedMessage =>
      'Without your permission, Övi can’t find stops nearby. Searching by name still works, of course.';

  @override
  String get nearbyDeniedForeverMessage =>
      'Location access is turned off. You can allow it in Settings – ideally “only while using the app”.';

  @override
  String get nearbyAskAgain => 'Ask again';

  @override
  String get nearbyOpenSettings => 'Open Settings';

  @override
  String get nearbyServiceOffTitle => 'Location services are off';

  @override
  String get nearbyServiceOffMessage =>
      'Turn on location services and try again.';

  @override
  String get nearbyUnavailableTitle => 'Övi can’t find you';

  @override
  String get nearbyUnavailableMessage =>
      'Your location couldn’t be determined right now. It often works better outdoors.';

  @override
  String get nearbyApproximate =>
      'Approximate location only: distances may be off.';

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
    return '$minutes min walk';
  }

  @override
  String nearbyStopSemantics(String name, String distance, String walk) {
    return '$name, $distance away, $walk';
  }

  @override
  String nearbyRadarSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Radar: $count stops nearby',
      one: 'Radar: 1 stop nearby',
      zero: 'Radar: no stops found',
    );
    return '$_temp0';
  }

  @override
  String weatherTemperature(int temp) {
    return '$temp°';
  }

  @override
  String weatherBadgeSemantics(String condition, int temp, String place) {
    return 'Weather at $place: $condition, $temp degrees';
  }

  @override
  String weatherBadgeSemanticsNoTemp(String condition, String place) {
    return 'Weather at $place: $condition';
  }

  @override
  String get appearanceLiveWeather => 'Real weather';

  @override
  String get appearanceLiveWeatherHint =>
      'Hourly for your first favourite stop, rounded to about 1 km.';

  @override
  String get aboutWeatherSource =>
      'Weather data: Open-Meteo.com (CC BY 4.0), using MeteoSwiss models';

  @override
  String get disruptionActive => 'Ongoing';

  @override
  String disruptionActiveUntil(String when) {
    return 'Ongoing · until $when';
  }

  @override
  String disruptionPlannedFrom(String when) {
    return 'Planned from $when';
  }

  @override
  String disruptionToday(String time) {
    return 'today $time';
  }

  @override
  String disruptionTomorrow(String time) {
    return 'tomorrow $time';
  }

  @override
  String get disruptionCauseConstruction => 'Engineering work';

  @override
  String get disruptionCauseWeather => 'Weather';

  @override
  String get disruptionCauseTechnical => 'Technical fault';

  @override
  String get disruptionCauseAccident => 'Accident';

  @override
  String get disruptionCauseEvent => 'Event';

  @override
  String get disruptionCauseOther => 'Disruption';

  @override
  String get disruptionPlanned => 'Planned';

  @override
  String get disruptionUnplanned => 'Unplanned';

  @override
  String get disruptionReason => 'Reason';

  @override
  String get disruptionConsequence => 'What does it mean?';

  @override
  String get disruptionRecommendation => 'Recommendation';

  @override
  String get disruptionDescription => 'Details';

  @override
  String get disruptionDuration => 'Duration';

  @override
  String get disruptionLines => 'Affected lines';

  @override
  String get disruptionStops => 'Affected stops';

  @override
  String disruptionMoreStops(int count) {
    return '+$count more';
  }

  @override
  String disruptionAffects(String names) {
    return 'Affects $names';
  }

  @override
  String get disruptionOpenHint => 'Disruption details';

  @override
  String get disruptionsNoFavoritesTitle => 'Nothing to watch yet';

  @override
  String get disruptionsNoFavoritesMessage =>
      'Save stops as favourites and Övi will report disruptions on your journeys here.';

  @override
  String get disruptionsSourceHint =>
      'Övi shows notices about the next departures at your favourite stops.';

  @override
  String get disruptionsLoading => 'Övi is checking for disruptions …';

  @override
  String disruptionsBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count disruptions',
      one: '1 disruption',
    );
    return '$_temp0';
  }

  @override
  String get disruptionResolved => 'Resolved';

  @override
  String get disruptionResolvedMessage => 'Övi is running normally again.';

  @override
  String disruptionAffected(String names) {
    return 'Affected $names';
  }

  @override
  String get disruptionDismiss => 'Dismiss';

  @override
  String get filterDirections => 'Direction';

  @override
  String filterDirectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count directions',
      one: '1 direction',
    );
    return '$_temp0';
  }

  @override
  String get directionSheetTitle => 'Which way are you going?';

  @override
  String get directionSheetHint =>
      'Övi then only shows these departures. For a favourite, the choice also applies to its card and the widget.';

  @override
  String directionTo(String destination) {
    return 'Towards $destination';
  }

  @override
  String directionAlso(String destinations) {
    return 'also: $destinations';
  }

  @override
  String get directionNotNow => 'No departure right now';

  @override
  String get directionAll => 'All directions';

  @override
  String get directionDone => 'Done';

  @override
  String directionSemantics(String line, String destination) {
    return 'Line $line towards $destination';
  }

  @override
  String get moreRoutines => 'Commute routines';

  @override
  String get moreRoutinesSubtitle => 'Övi checks that everything runs on time';

  @override
  String get routinesEmptyTitle => 'No routine yet';

  @override
  String get routinesEmptyMessage =>
      'Open your stop’s departure board, pick the direction and tap “Save as routine”.';

  @override
  String get routineNew => 'New routine';

  @override
  String get routineEditTitle => 'Edit routine';

  @override
  String get routinePickStop => 'For which stop?';

  @override
  String get routineSearchStop => 'Search another stop';

  @override
  String get boardSaveRoutine => 'Save as routine';

  @override
  String get routineNameLabel => 'Name (optional)';

  @override
  String get routineDays => 'Days';

  @override
  String get routineTime => 'Time window';

  @override
  String routineFrom(String time) {
    return 'From $time';
  }

  @override
  String routineUntil(String time) {
    return 'Until $time';
  }

  @override
  String get routineTimeInvalid => 'The end must be after the start.';

  @override
  String get routineDaysEmpty => 'Pick at least one day.';

  @override
  String get routineDirections => 'Lines and directions';

  @override
  String get routineAllDepartures => 'All departures';

  @override
  String get routineChange => 'Change';

  @override
  String get routineNotify => 'Notifications';

  @override
  String get routineNotifySubtitle =>
      'On cancellations, platform changes, disruptions and delays';

  @override
  String routineDelayThreshold(int minutes) {
    return 'Report delays from $minutes min';
  }

  @override
  String get routineSaved => 'Routine saved';

  @override
  String get routineDelete => 'Delete routine';

  @override
  String get routineDeleted => 'Routine deleted';

  @override
  String get routineWorkdays => 'Mon–Fri';

  @override
  String get routineEveryDay => 'Every day';

  @override
  String routineSummary(String days, String from, String until) {
    return '$days · $from–$until';
  }

  @override
  String get routinePauseToday => 'Not today';

  @override
  String get routinePausedToday => 'Paused today';

  @override
  String get routineResume => 'Resume';

  @override
  String routineSoon(String time) {
    return 'Starting soon · from $time';
  }

  @override
  String routineActive(String time) {
    return 'On your way until $time';
  }

  @override
  String get routineLightGreen => 'All on time';

  @override
  String get routineLightYellow => 'Delay or change';

  @override
  String get routineLightRed => 'Cancellation or disruption';

  @override
  String get routineLightUnknown => 'No matching departure';

  @override
  String get routinesTodayTitle => 'Your routines';

  @override
  String routineOptions(String name) {
    return 'Options for $name';
  }

  @override
  String routineAlertTrip(String line, String destination, String time) {
    return '$line to $destination, $time';
  }

  @override
  String routineAlertCancelled(String trip) {
    return '$trip is cancelled.';
  }

  @override
  String routineAlertDelay(String trip, int minutes) {
    return '$trip: $minutes min late';
  }

  @override
  String routineAlertQuay(String trip, String quay) {
    return '$trip now leaves from platform $quay.';
  }

  @override
  String get notificationChannelDescription =>
      'Cancellations, delays and disruptions on your routines';

  @override
  String get routineNotifyDenied =>
      'Notifications are turned off. You can allow them in the system settings – the status still shows under “Today”.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingDone => 'Let’s go';

  @override
  String onboardingStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Hi, I’m Övi!';

  @override
  String get onboardingWelcomeMessage =>
      'I show you the next departures, warn you about disruptions and tell you whether your tram is on time. No account, no ads, no tracking.';

  @override
  String get onboardingStopTitle => 'Where do you get on?';

  @override
  String get onboardingStopMessage =>
      'Save your stop as a favourite. Its departures then show right on “Today” and in the widget – only in your direction, if you like.';

  @override
  String get onboardingSearch => 'Search a stop';

  @override
  String get onboardingNearby => 'Nearby';

  @override
  String get onboardingRoutineTitle => 'Övi looks out for you';

  @override
  String get onboardingRoutineMessage =>
      'Set up a commute routine, e.g. Mon–Fri at 7:15 towards Bern. Övi only speaks up when something is wrong. I only ask for notification permission when you save a routine.';

  @override
  String get routineQuietTitle => 'Quiet hours';

  @override
  String routineQuietSubtitle(String from, String until) {
    return 'No notifications from $from to $until';
  }

  @override
  String get routineQuietOff => 'Notifications at any time';

  @override
  String get routineQuietChange => 'Change times';

  @override
  String get privacyContactTitle => 'Controller';

  @override
  String get privacyCountry => 'Switzerland';

  @override
  String get privacyFull => 'Full privacy policy';

  @override
  String get privacyImprint => 'Legal notice';

  @override
  String get privacyMail => 'Send an email';

  @override
  String linkOpenFailed(String url) {
    return 'Could not open the link: $url';
  }

  @override
  String get searchModeStops => 'Stop';

  @override
  String get searchModeJourney => 'Journey';

  @override
  String get journeyFrom => 'From';

  @override
  String get journeyTo => 'To';

  @override
  String get journeyPickFrom => 'Choose start';

  @override
  String get journeyPickTo => 'Choose destination';

  @override
  String get journeySwap => 'Swap start and destination';

  @override
  String get journeyHere => 'My location';

  @override
  String get journeyHereHint =>
      'Only determined for this search, rounded to about 100 m';

  @override
  String get journeyFavorites => 'Favourites';

  @override
  String get journeyRecent => 'Recently searched';

  @override
  String get journeyNow => 'Now';

  @override
  String get journeyTimeTitle => 'When?';

  @override
  String get journeyDeparture => 'Departure';

  @override
  String get journeyArrival => 'Arrival';

  @override
  String get journeyToday => 'Today';

  @override
  String get journeyTomorrow => 'Tomorrow';

  @override
  String get journeyApply => 'Apply';

  @override
  String get journeyIdleTitle => 'Where to?';

  @override
  String get journeyIdleMessage =>
      'Choose start and destination – Övi finds you the best connections.';

  @override
  String get journeySame => 'Start and destination are the same.';

  @override
  String get journeyNoneTitle => 'No connection found';

  @override
  String get journeyNoneMessage => 'Try another time or stop.';

  @override
  String get journeyLoading => 'Övi is looking for connections …';

  @override
  String get journeyLater => 'Later connections';

  @override
  String get journeyDisrupted => 'Disruption on this journey';

  @override
  String get journeyBroken => 'Part of it is cancelled';

  @override
  String get journeyDetailTitle => 'Your journey';

  @override
  String get journeySaveRoutine => 'Save as routine';

  @override
  String get journeyLocationTitle => 'Övi can’t find you';

  @override
  String get journeyLocationMessage =>
      'Without your location, Övi needs a stop as start. You can allow access in the settings.';

  @override
  String journeyDepartAt(String time) {
    return 'Depart $time';
  }

  @override
  String journeyArriveAt(String time) {
    return 'Arrive $time';
  }

  @override
  String journeyMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String journeyHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String journeyTransfers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes',
      one: '1 change',
      zero: 'direct',
    );
    return '$_temp0';
  }

  @override
  String journeyWalk(int minutes) {
    return '$minutes min walk';
  }

  @override
  String journeyDirection(String destination) {
    return 'towards $destination';
  }

  @override
  String journeySummary(
    String departure,
    String arrival,
    String duration,
    String transfers,
  ) {
    return 'Departs $departure, arrives $arrival, $duration, $transfers';
  }

  @override
  String journeyRoutineName(String destination) {
    return 'To $destination';
  }

  @override
  String get disruptionsSwissTitle => 'All of Switzerland';

  @override
  String get disruptionsSwissFilter => 'Filter by line or stop';

  @override
  String get disruptionsSwissSource =>
      'Source: Swiss public transport event information (SIRI-SX), updated about every 5 minutes.';

  @override
  String get disruptionsSwissUnavailableTitle =>
      'Disruption service unavailable';

  @override
  String get disruptionsSwissUnavailableMessage =>
      'You still see the disruptions at your favourite stops.';

  @override
  String get disruptionsSwissNoMatch => 'No matching disruption';

  @override
  String disruptionsSwissCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count disruptions',
      one: '1 disruption',
      zero: 'No disruptions right now',
    );
    return '$_temp0';
  }
}
