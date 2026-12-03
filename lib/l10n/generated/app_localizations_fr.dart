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
  String get searchComingTitle => 'La recherche arrive bientôt';

  @override
  String get searchComingMessage => 'Övi apprend tous les arrêts de Suisse.';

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
  String get morePrivacySubtitle => 'Pas de compte, pas de traçage';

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
      'Övi n\'a besoin d\'aucun compte et ne collecte aucune donnée d\'utilisation. Les favoris et réglages sont enregistrés uniquement sur cet appareil. Pour les horaires, les identifiants d\'arrêts sont transmis à opentransportdata.swiss ; ton adresse IP y est techniquement visible.';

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
      'Pour l’instant, le temps suit la saison. Ici, tu peux essayer chaque météo – jusqu’au prochain démarrage de l’app.';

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
}
