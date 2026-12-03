// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Övi';

  @override
  String get navToday => 'Oggi';

  @override
  String get navSearch => 'Cerca';

  @override
  String get navDisruptions => 'Perturbazioni';

  @override
  String get navMore => 'Altro';

  @override
  String get greetingMorning => 'Buongiorno';

  @override
  String get greetingDay => 'Ciao';

  @override
  String get greetingEvening => 'Buonasera';

  @override
  String get greetingNight => 'Buonanotte';

  @override
  String get sceneSemantics =>
      'Illustrazione: Övi, il piccolo tram, attraversa un paesaggio svizzero';

  @override
  String get emptyFavoritesTitle => 'Ancora nessun preferito';

  @override
  String get emptyFavoritesMessage =>
      'Salva le tue fermate per vedere a colpo d\'occhio quando si parte.';

  @override
  String get emptyFavoritesAction => 'Cerca una fermata';

  @override
  String get searchComingTitle => 'La ricerca arriva presto';

  @override
  String get searchComingMessage =>
      'Övi sta imparando tutte le fermate della Svizzera.';

  @override
  String get noDisruptionsTitle => 'Tutto a posto';

  @override
  String get noDisruptionsMessage =>
      'Nessuna perturbazione nota sulle tue linee.';

  @override
  String get moreAppearance => 'Aspetto';

  @override
  String get moreAppearanceSubtitle => 'Colore, chiaro/scuro, lingua';

  @override
  String get morePrivacy => 'Protezione dei dati';

  @override
  String get morePrivacySubtitle => 'Nessun account, nessun tracciamento';

  @override
  String get moreAbout => 'Informazioni su Övi';

  @override
  String get moreAboutSubtitle => 'Fonti dei dati e licenze';

  @override
  String get appearanceAccentTitle => 'Di che colore è il tuo Övi?';

  @override
  String get appearanceThemeTitle => 'Chiaro o scuro';

  @override
  String get appearanceThemeSystem => 'Sistema';

  @override
  String get appearanceThemeLight => 'Chiaro';

  @override
  String get appearanceThemeDark => 'Scuro';

  @override
  String get appearanceLanguageTitle => 'Lingua';

  @override
  String get appearanceLanguageSystem => 'Come il sistema';

  @override
  String accentSelected(String accent) {
    return '$accent, selezionato';
  }

  @override
  String mascotPreviewSemantics(String accent) {
    return 'Övi nel colore $accent';
  }

  @override
  String get privacyTitle => 'I tuoi dati restano con te';

  @override
  String get privacyBody =>
      'Övi non richiede un account e non raccoglie dati di utilizzo. Preferiti e impostazioni vengono salvati solo su questo dispositivo. Per gli orari, gli identificativi delle fermate vengono trasmessi a opentransportdata.swiss; il tuo indirizzo IP è tecnicamente visibile.';

  @override
  String get aboutDataSource => 'Dati d\'orario: opentransportdata.swiss';

  @override
  String get aboutUnofficial =>
      'Övi non è un\'app ufficiale di un\'impresa di trasporto.';

  @override
  String get aboutLicenses => 'Licenze open source';

  @override
  String aboutVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get appearanceWeatherTitle => 'Il meteo nel mondo di Övi';

  @override
  String get appearanceWeatherHint =>
      'Per ora il meteo segue la stagione. Qui puoi provare ogni tempo – fino al prossimo avvio dell’app.';

  @override
  String get weatherAuto => 'Automatico';

  @override
  String get weatherClear => 'Soleggiato';

  @override
  String get weatherCloudy => 'Nuvoloso';

  @override
  String get weatherFog => 'Nebbia';

  @override
  String get weatherRain => 'Pioggia';

  @override
  String get weatherThunderstorm => 'Temporale';

  @override
  String get weatherSnow => 'Neve';
}
