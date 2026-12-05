// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Övi';

  @override
  String get navToday => 'Aujourd\'hui';

  @override
  String get navSearch => 'Rechercher';

  @override
  String get navDisruptions => 'Perturbations';

  @override
  String get navMore => 'Plus';

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get greetingDay => 'Salut';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get greetingNight => 'Bonne nuit';

  @override
  String get sceneSemantics =>
      'Illustration : Övi, le petit tram, traverse un paysage suisse';

  @override
  String get emptyFavoritesTitle => 'Pas encore de favoris';

  @override
  String get emptyFavoritesMessage =>
      'Enregistre tes arrêts pour voir d\'un coup d\'œil quand ça part.';

  @override
  String get emptyFavoritesAction => 'Chercher un arrêt';

  @override
  String get noDisruptionsTitle => 'Tout roule';

  @override
  String get noDisruptionsMessage =>
      'Aucune perturbation connue sur tes lignes.';

  @override
  String get moreAppearance => 'Apparence';

  @override
  String get moreAppearanceSubtitle => 'Couleur, clair/sombre, langue';

  @override
  String get morePrivacy => 'Protection des données';

  @override
  String get morePrivacySubtitle =>
      'Pas de compte, pas de traçage, mentions légales';

  @override
  String get moreAbout => 'À propos d\'Övi';

  @override
  String get moreAboutSubtitle => 'Sources de données et licences';

  @override
  String get appearanceAccentTitle => 'De quelle couleur est ton Övi ?';

  @override
  String get appearanceThemeTitle => 'Clair ou sombre';

  @override
  String get appearanceThemeSystem => 'Système';

  @override
  String get appearanceThemeLight => 'Clair';

  @override
  String get appearanceThemeDark => 'Sombre';

  @override
  String get appearanceLanguageTitle => 'Langue';

  @override
  String get appearanceLanguageSystem => 'Comme le système';

  @override
  String accentSelected(String accent) {
    return '$accent, sélectionné';
  }

  @override
  String mascotPreviewSemantics(String accent) {
    return 'Övi en couleur $accent';
  }

  @override
  String get privacyTitle => 'Tes données restent chez toi';

  @override
  String get privacyBody =>
      'Övi n’a pas besoin de compte et ne collecte aucune donnée d’utilisation. Favoris, historique de recherche, réglages et départs mis en cache restent uniquement sur cet appareil. Pour consulter l’horaire, les termes recherchés et les identifiants d’arrêts sont transmis à opentransportdata.swiss ; ces requêtes passent par le serveur Övi chez Infomaniak en Suisse. Il ne voit ton adresse IP que brièvement pour la limite par appareil et n’enregistre ni celle-ci ni les requêtes ; opentransportdata.swiss et Open-Meteo ne voient que le serveur. Övi n’utilise ta position que si tu ouvres « À proximité » ou choisis « Ma position » pour un itinéraire et l’autorises, et seulement tant que l’app est ouverte. Elle est arrondie à environ 100 m avant l’envoi et n’est jamais enregistrée. Pour la météo du monde d’Övi, Övi interroge Open-Meteo au plus une fois par heure sur la météo à ton premier arrêt favori, arrondi à environ 1 km. Tu peux le désactiver sous Apparence. Les trajets réguliers (arrêt, directions, jours, plage horaire) restent eux aussi uniquement sur cet appareil. Pour pouvoir t’avertir, l’app consulte en arrière-plan les départs de cet arrêt seulement de 30 minutes avant jusqu’à la fin d’une plage horaire, au plus environ toutes les 5 minutes. Les notifications sont créées sur l’appareil, sans service push.';

  @override
  String get aboutDataSource => 'Données horaires : opentransportdata.swiss';

  @override
  String get aboutUnofficial =>
      'Övi n\'est pas une application officielle d\'une entreprise de transport.';

  @override
  String get aboutLicenses => 'Licences open source';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get appearanceWeatherTitle => 'Le temps dans le monde d’Övi';

  @override
  String get appearanceWeatherHint =>
      'Sans favori ou si désactivé, la météo suit la saison. Pour essayer, tu peux choisir ici n’importe quelle météo – jusqu’au prochain démarrage de l’app.';

  @override
  String get weatherAuto => 'Automatique';

  @override
  String get weatherClear => 'Ensoleillé';

  @override
  String get weatherCloudy => 'Nuageux';

  @override
  String get weatherFog => 'Brouillard';

  @override
  String get weatherRain => 'Pluie';

  @override
  String get weatherThunderstorm => 'Orage';

  @override
  String get weatherSnow => 'Neige';

  @override
  String get searchHint => 'Rechercher un arrêt';

  @override
  String get searchClear => 'Effacer';

  @override
  String get searchRecentTitle => 'Recherches récentes';

  @override
  String get searchRecentClear => 'Effacer l’historique';

  @override
  String get searchIdleTitle => 'On va où ?';

  @override
  String get searchIdleMessage =>
      'Tape le nom d’un arrêt – Övi garde l’œil ouvert.';

  @override
  String get searchLoading => 'Övi cherche …';

  @override
  String get searchNoResultsTitle => 'Aucun résultat';

  @override
  String searchNoResultsMessage(String query) {
    return 'Övi ne connaît aucun arrêt pour « $query ». Une faute de frappe ?';
  }

  @override
  String get favoriteAdd => 'Ajouter aux favoris';

  @override
  String get favoriteRemove => 'Retirer des favoris';

  @override
  String favoriteAdded(String name) {
    return '$name est maintenant un favori';
  }

  @override
  String favoriteRemoved(String name) {
    return '$name retiré';
  }

  @override
  String get undo => 'Annuler';

  @override
  String get favoritesTitle => 'Mes arrêts';

  @override
  String get favoriteEdit => 'Modifier';

  @override
  String get favoriteEditTitle => 'Modifier le favori';

  @override
  String get favoriteNameLabel => 'Nom personnalisé';

  @override
  String get favoriteIconLabel => 'Symbole';

  @override
  String get favoriteNoIcon => 'Aucun';

  @override
  String favoriteOptions(String name) {
    return 'Options pour $name';
  }

  @override
  String get favoriteMoveUp => 'Monter';

  @override
  String get favoriteMoveDown => 'Descendre';

  @override
  String get favoriteAllDepartures => 'Tous les départs';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get retry => 'Réessayer';

  @override
  String get refresh => 'Actualiser';

  @override
  String get boardLoading => 'Övi va chercher les départs …';

  @override
  String boardUpdatedAt(String time) {
    return 'État à $time';
  }

  @override
  String boardOfflineBanner(String time) {
    return 'Pas de connexion – état à $time.';
  }

  @override
  String get boardEmptyTitle => 'Rien ne part pour l’instant';

  @override
  String get boardEmptyMessage => 'Övi fait une sieste. Repasse plus tard.';

  @override
  String get boardFilteredEmpty => 'Rien ne part avec ce filtre.';

  @override
  String get filterAll => 'Tous';

  @override
  String get filterReset => 'Réinitialiser le filtre';

  @override
  String get failureOfflineTitle => 'Pas de réseau';

  @override
  String get failureOfflineMessage =>
      'Övi est dans une zone blanche. Vérifie ta connexion.';

  @override
  String get failureRateLimitedTitle => 'Petite pause';

  @override
  String get failureRateLimitedMessage =>
      'Trop de demandes en ce moment. Réessaie dans une minute.';

  @override
  String get failureUnauthorizedTitle => 'Pas d’accès';

  @override
  String get failureUnauthorizedMessage =>
      'L’accès à l’horaire est bloqué. Une mise à jour de l’app corrige cela.';

  @override
  String get failureServiceTitle => 'Horaire perturbé';

  @override
  String get failureServiceMessage =>
      'Le service d’horaire a des soucis. Réessaie dans un instant.';

  @override
  String get failureInvalidTitle => 'Réponse inattendue';

  @override
  String get failureInvalidMessage =>
      'Övi ne comprend pas la réponse de l’horaire.';

  @override
  String get failureUnknownTitle => 'Övi s’est égaré';

  @override
  String get failureUnknownMessage =>
      'Quelque chose s’est mal passé. Réessaie.';

  @override
  String get departureNow => 'maint.';

  @override
  String departureInMinutes(int minutes) {
    return 'dans $minutes′';
  }

  @override
  String get departureCancelled => 'Supprimé';

  @override
  String departureDelay(int minutes) {
    return '+$minutes′';
  }

  @override
  String departureQuay(String quay) {
    return 'Voie $quay';
  }

  @override
  String departureEdge(String quay) {
    return 'Quai $quay';
  }

  @override
  String get departureQuayChanged => 'Changement de voie';

  @override
  String get departureDisruption => 'Perturbation';

  @override
  String departureSemantics(String mode, String line, String destination) {
    return '$mode $line vers $destination';
  }

  @override
  String departureInMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'dans $minutes minutes',
      one: 'dans 1 minute',
    );
    return '$_temp0';
  }

  @override
  String departureAtLong(String time) {
    return 'à $time';
  }

  @override
  String departureDelayLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes de retard',
      one: '1 minute de retard',
    );
    return '$_temp0';
  }

  @override
  String departureQuayChangedLong(String quay) {
    return 'Changement de voie, maintenant $quay';
  }

  @override
  String get modeTrain => 'Train';

  @override
  String get modeSbahn => 'RER';

  @override
  String get modeTram => 'Tram';

  @override
  String get modeBus => 'Bus';

  @override
  String get modeShip => 'Bateau';

  @override
  String get modeCablecar => 'Téléphérique';

  @override
  String get modeFunicular => 'Funiculaire';

  @override
  String get modeCogwheel => 'Train à crémaillère';

  @override
  String get modeMetro => 'Métro';

  @override
  String get modeOther => 'Autre';

  @override
  String get demoBanner =>
      'Horaire de démo : Övi affiche des départs fictifs, car cette version n’a pas accès à l’API d’horaire.';

  @override
  String get nearbyTitle => 'À proximité';

  @override
  String get nearbyEntrySubtitle => 'Les arrêts autour de toi';

  @override
  String get nearbyIntroTitle => 'Qu’est-ce qui part près d’ici ?';

  @override
  String get nearbyIntroMessage =>
      'Pour cela, Övi a besoin de ta position – seulement maintenant et seulement tant que l’app est ouverte. Elle est arrondie à environ 100 m avant d’être envoyée à l’horaire, et n’est enregistrée nulle part.';

  @override
  String get nearbyIntroAllow => 'Utiliser ma position';

  @override
  String get nearbyLocating => 'Övi regarde autour …';

  @override
  String get nearbyEmptyTitle => 'Aucun arrêt à l’horizon';

  @override
  String get nearbyEmptyMessage =>
      'Même dans un rayon de 5 km, Övi n’a rien trouvé. Cherche plutôt l’arrêt par son nom.';

  @override
  String get nearbyDeniedTitle => 'Pas de position, pas de radar';

  @override
  String get nearbyDeniedMessage =>
      'Sans ton autorisation, Övi ne trouve pas d’arrêts à proximité. La recherche par nom fonctionne bien sûr quand même.';

  @override
  String get nearbyDeniedForeverMessage =>
      'L’accès à la position est désactivé. Tu peux l’autoriser dans les réglages – idéalement « uniquement pendant l’utilisation ».';

  @override
  String get nearbyAskAgain => 'Redemander';

  @override
  String get nearbyOpenSettings => 'Ouvrir les réglages';

  @override
  String get nearbyServiceOffTitle =>
      'Le service de localisation est désactivé';

  @override
  String get nearbyServiceOffMessage =>
      'Active le service de localisation et réessaie.';

  @override
  String get nearbyUnavailableTitle => 'Övi ne te trouve pas';

  @override
  String get nearbyUnavailableMessage =>
      'Impossible de déterminer ta position pour le moment. À l’air libre, ça marche souvent mieux.';

  @override
  String get nearbyApproximate =>
      'Position approximative : les distances peuvent être imprécises.';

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
    return '$minutes min à pied';
  }

  @override
  String nearbyStopSemantics(String name, String distance, String walk) {
    return '$name, à $distance, $walk';
  }

  @override
  String nearbyRadarSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Radar : $count arrêts à proximité',
      one: 'Radar : 1 arrêt à proximité',
      zero: 'Radar : aucun arrêt trouvé',
    );
    return '$_temp0';
  }

  @override
  String weatherTemperature(int temp) {
    return '$temp°';
  }

  @override
  String weatherBadgeSemantics(String condition, int temp, String place) {
    return 'Météo à $place : $condition, $temp degrés';
  }

  @override
  String weatherBadgeSemanticsNoTemp(String condition, String place) {
    return 'Météo à $place : $condition';
  }

  @override
  String get appearanceLiveWeather => 'Météo réelle';

  @override
  String get appearanceLiveWeatherHint =>
      'Toutes les heures pour ton premier arrêt favori, arrondi à environ 1 km.';

  @override
  String get aboutWeatherSource =>
      'Données météo : Open-Meteo.com (CC BY 4.0), avec les modèles de MétéoSuisse';

  @override
  String get disruptionActive => 'En cours';

  @override
  String disruptionActiveUntil(String when) {
    return 'En cours · jusqu’à $when';
  }

  @override
  String disruptionPlannedFrom(String when) {
    return 'Prévu dès $when';
  }

  @override
  String disruptionToday(String time) {
    return 'aujourd’hui $time';
  }

  @override
  String disruptionTomorrow(String time) {
    return 'demain $time';
  }

  @override
  String get disruptionCauseConstruction => 'Travaux';

  @override
  String get disruptionCauseWeather => 'Météo';

  @override
  String get disruptionCauseTechnical => 'Dérangement technique';

  @override
  String get disruptionCauseAccident => 'Accident';

  @override
  String get disruptionCauseEvent => 'Manifestation';

  @override
  String get disruptionCauseOther => 'Perturbation';

  @override
  String get disruptionPlanned => 'Planifié';

  @override
  String get disruptionUnplanned => 'Imprévu';

  @override
  String get disruptionReason => 'Cause';

  @override
  String get disruptionConsequence => 'Qu’est-ce que ça change ?';

  @override
  String get disruptionRecommendation => 'Recommandation';

  @override
  String get disruptionDescription => 'Détails';

  @override
  String get disruptionDuration => 'Durée';

  @override
  String get disruptionLines => 'Lignes concernées';

  @override
  String get disruptionStops => 'Arrêts concernés';

  @override
  String disruptionMoreStops(int count) {
    return '+$count autres';
  }

  @override
  String disruptionAffects(String names) {
    return 'Concerne $names';
  }

  @override
  String get disruptionOpenHint => 'Détails de la perturbation';

  @override
  String get disruptionsNoFavoritesTitle => 'Rien à surveiller pour l’instant';

  @override
  String get disruptionsNoFavoritesMessage =>
      'Enregistre des arrêts en favoris, et Övi te signalera ici les perturbations sur tes trajets.';

  @override
  String get disruptionsSourceHint =>
      'Övi affiche les avis concernant les prochains départs de tes arrêts favoris.';

  @override
  String get disruptionsLoading => 'Övi cherche des perturbations …';

  @override
  String disruptionsBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perturbations',
      one: '1 perturbation',
    );
    return '$_temp0';
  }

  @override
  String get disruptionResolved => 'Résolu';

  @override
  String get disruptionResolvedMessage => 'Övi roule de nouveau normalement.';

  @override
  String disruptionAffected(String names) {
    return 'Concernait $names';
  }

  @override
  String get disruptionDismiss => 'Masquer';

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
  String get directionSheetTitle => 'Dans quelle direction vas-tu ?';

  @override
  String get directionSheetHint =>
      'Övi n’affichera alors que ces départs. Pour un favori, le choix vaut aussi pour la carte et le widget.';

  @override
  String directionTo(String destination) {
    return 'Direction $destination';
  }

  @override
  String directionAlso(String destinations) {
    return 'aussi : $destinations';
  }

  @override
  String get directionNotNow => 'Aucun départ pour l’instant';

  @override
  String get directionAll => 'Toutes les directions';

  @override
  String get directionDone => 'Terminé';

  @override
  String directionSemantics(String line, String destination) {
    return 'Ligne $line direction $destination';
  }

  @override
  String get moreRoutines => 'Trajets réguliers';

  @override
  String get moreRoutinesSubtitle =>
      'Övi vérifie pour toi que tout est à l’heure';

  @override
  String get routinesEmptyTitle => 'Aucun trajet régulier';

  @override
  String get routinesEmptyMessage =>
      'Ouvre le tableau des départs de ton arrêt, choisis la direction et touche « Enregistrer comme trajet ».';

  @override
  String get routineNew => 'Nouveau trajet';

  @override
  String get routineEditTitle => 'Modifier le trajet';

  @override
  String get routinePickStop => 'Pour quel arrêt ?';

  @override
  String get routineSearchStop => 'Chercher un autre arrêt';

  @override
  String get boardSaveRoutine => 'Enregistrer comme trajet';

  @override
  String get routineNameLabel => 'Nom (facultatif)';

  @override
  String get routineDays => 'Jours';

  @override
  String get routineTime => 'Plage horaire';

  @override
  String routineFrom(String time) {
    return 'Dès $time';
  }

  @override
  String routineUntil(String time) {
    return 'Jusqu’à $time';
  }

  @override
  String get routineTimeInvalid => 'La fin doit être après le début.';

  @override
  String get routineDaysEmpty => 'Choisis au moins un jour.';

  @override
  String get routineDirections => 'Lignes et directions';

  @override
  String get routineAllDepartures => 'Tous les départs';

  @override
  String get routineChange => 'Modifier';

  @override
  String get routineNotify => 'Notifications';

  @override
  String get routineNotifySubtitle =>
      'En cas de suppression, changement de voie, perturbation ou retard';

  @override
  String routineDelayThreshold(int minutes) {
    return 'Signaler un retard dès $minutes min';
  }

  @override
  String get routineSaved => 'Trajet enregistré';

  @override
  String get routineDelete => 'Supprimer le trajet';

  @override
  String get routineDeleted => 'Trajet supprimé';

  @override
  String get routineWorkdays => 'lu–ve';

  @override
  String get routineEveryDay => 'Tous les jours';

  @override
  String routineSummary(String days, String from, String until) {
    return '$days · $from–$until';
  }

  @override
  String get routinePauseToday => 'Pas aujourd’hui';

  @override
  String get routinePausedToday => 'En pause aujourd’hui';

  @override
  String get routineResume => 'Reprendre';

  @override
  String routineSoon(String time) {
    return 'Bientôt · dès $time';
  }

  @override
  String routineActive(String time) {
    return 'En route jusqu’à $time';
  }

  @override
  String get routineLightGreen => 'Tout est à l’heure';

  @override
  String get routineLightYellow => 'Retard ou changement';

  @override
  String get routineLightRed => 'Suppression ou perturbation';

  @override
  String get routineLightUnknown => 'Aucun départ correspondant';

  @override
  String get routinesTodayTitle => 'Tes trajets';

  @override
  String routineOptions(String name) {
    return 'Options pour $name';
  }

  @override
  String routineAlertTrip(String line, String destination, String time) {
    return '$line vers $destination, $time';
  }

  @override
  String routineAlertCancelled(String trip) {
    return '$trip est supprimé.';
  }

  @override
  String routineAlertDelay(String trip, int minutes) {
    return '$trip : $minutes min de retard';
  }

  @override
  String routineAlertQuay(String trip, String quay) {
    return '$trip part maintenant de la voie/du quai $quay.';
  }

  @override
  String get notificationChannelDescription =>
      'Suppressions, retards et perturbations de tes trajets';

  @override
  String get routineNotifyDenied =>
      'Les notifications sont désactivées. Tu peux les autoriser dans les réglages du système – le statut reste visible sous « Aujourd’hui ».';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingDone => 'C’est parti';

  @override
  String onboardingStep(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Salut, je suis Övi !';

  @override
  String get onboardingWelcomeMessage =>
      'Je te montre les prochains départs, t’avertis en cas de perturbation et te dis si ton tram est à l’heure. Sans compte, sans pub, sans pistage.';

  @override
  String get onboardingStopTitle => 'Où montes-tu ?';

  @override
  String get onboardingStopMessage =>
      'Enregistre ton arrêt comme favori. Ses départs s’affichent alors directement sous « Aujourd’hui » et dans le widget – si tu veux, seulement dans ta direction.';

  @override
  String get onboardingSearch => 'Chercher un arrêt';

  @override
  String get onboardingNearby => 'À proximité';

  @override
  String get onboardingRoutineTitle => 'Övi veille sur toi';

  @override
  String get onboardingRoutineMessage =>
      'Crée un trajet régulier, p. ex. du lu au ve à 7 h 15 direction Berne. Övi ne se manifeste que si quelque chose ne va pas. Je ne demande l’autorisation pour les notifications que lorsque tu enregistres un trajet.';

  @override
  String get routineQuietTitle => 'Heures calmes';

  @override
  String routineQuietSubtitle(String from, String until) {
    return 'Pas de notifications de $from à $until';
  }

  @override
  String get routineQuietOff => 'Notifications à toute heure';

  @override
  String get routineQuietChange => 'Modifier les heures';

  @override
  String get privacyContactTitle => 'Responsable';

  @override
  String get privacyCountry => 'Suisse';

  @override
  String get privacyFull => 'Déclaration de protection des données complète';

  @override
  String get privacyImprint => 'Mentions légales';

  @override
  String get privacyMail => 'Écrire un e-mail';

  @override
  String linkOpenFailed(String url) {
    return 'Impossible d’ouvrir le lien : $url';
  }

  @override
  String get searchModeStops => 'Arrêt';

  @override
  String get searchModeJourney => 'Itinéraire';

  @override
  String get journeyFrom => 'De';

  @override
  String get journeyTo => 'À';

  @override
  String get journeyPickFrom => 'Choisir le départ';

  @override
  String get journeyPickTo => 'Choisir la destination';

  @override
  String get journeySwap => 'Inverser départ et destination';

  @override
  String get journeyHere => 'Ma position';

  @override
  String get journeyHereHint =>
      'Déterminée seulement pour cette recherche, arrondie à environ 100 m';

  @override
  String get journeyFavorites => 'Favoris';

  @override
  String get journeyRecent => 'Recherches récentes';

  @override
  String get journeyNow => 'Maintenant';

  @override
  String get journeyTimeTitle => 'Quand ?';

  @override
  String get journeyDeparture => 'Départ';

  @override
  String get journeyArrival => 'Arrivée';

  @override
  String get journeyToday => 'Aujourd’hui';

  @override
  String get journeyTomorrow => 'Demain';

  @override
  String get journeyApply => 'Appliquer';

  @override
  String get journeyIdleTitle => 'Où vas-tu ?';

  @override
  String get journeyIdleMessage =>
      'Choisis le départ et la destination – Övi te cherche les meilleures correspondances.';

  @override
  String get journeySame => 'Le départ et la destination sont identiques.';

  @override
  String get journeyNoneTitle => 'Aucune correspondance trouvée';

  @override
  String get journeyNoneMessage => 'Essaie une autre heure ou un autre arrêt.';

  @override
  String get journeyLoading => 'Övi cherche des correspondances …';

  @override
  String get journeyLater => 'Correspondances suivantes';

  @override
  String get journeyDisrupted => 'Perturbation sur cet itinéraire';

  @override
  String get journeyBroken => 'Une partie est supprimée';

  @override
  String get journeyDetailTitle => 'Ton itinéraire';

  @override
  String get journeySaveRoutine => 'Enregistrer comme trajet régulier';

  @override
  String get journeyLocationTitle => 'Övi ne te trouve pas';

  @override
  String get journeyLocationMessage =>
      'Sans position, Övi a besoin d’un arrêt comme départ. Tu peux autoriser l’accès dans les réglages.';

  @override
  String journeyDepartAt(String time) {
    return 'Départ $time';
  }

  @override
  String journeyArriveAt(String time) {
    return 'Arrivée $time';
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
      other: '$count correspondances',
      one: '1 correspondance',
      zero: 'direct',
    );
    return '$_temp0';
  }

  @override
  String journeyWalk(int minutes) {
    return '$minutes min à pied';
  }

  @override
  String journeyDirection(String destination) {
    return 'Direction $destination';
  }

  @override
  String journeySummary(
    String departure,
    String arrival,
    String duration,
    String transfers,
  ) {
    return 'Départ $departure, arrivée $arrival, $duration, $transfers';
  }

  @override
  String journeyRoutineName(String destination) {
    return 'Vers $destination';
  }

  @override
  String get disruptionsSwissTitle => 'Toute la Suisse';

  @override
  String get disruptionsSwissFilter => 'Filtrer par ligne ou arrêt';

  @override
  String get disruptionsSwissSource =>
      'Source : informations sur les événements des transports publics suisses (SIRI-SX), actualisées environ toutes les 5 minutes.';

  @override
  String get disruptionsSwissUnavailableTitle =>
      'Service des perturbations indisponible';

  @override
  String get disruptionsSwissUnavailableMessage =>
      'Tu vois quand même les perturbations à tes arrêts favoris.';

  @override
  String get disruptionsSwissNoMatch => 'Aucune perturbation correspondante';

  @override
  String disruptionsSwissCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perturbations',
      one: '1 perturbation',
      zero: 'Aucune perturbation',
    );
    return '$_temp0';
  }
}
