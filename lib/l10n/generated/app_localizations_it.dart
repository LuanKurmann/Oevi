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
  String get morePrivacySubtitle =>
      'Nessun account, nessun tracciamento, note legali';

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
      'Övi non richiede un account e non raccoglie dati d’uso. Preferiti, cronologia delle ricerche, impostazioni e partenze memorizzate restano solo su questo dispositivo. Per consultare l’orario, i termini di ricerca e gli identificativi delle fermate vengono trasmessi a opentransportdata.swiss; queste richieste passano dal server Övi presso Infomaniak in Svizzera. Vede il tuo indirizzo IP solo brevemente per il limite per dispositivo e non salva né l’indirizzo né le richieste; opentransportdata.swiss e Open-Meteo vedono solo il server. Övi usa la tua posizione solo se apri «Nelle vicinanze» o scegli «La mia posizione» per un collegamento e lo consenti, e solo finché l’app è aperta. Prima dell’invio viene arrotondata a circa 100 m e non viene mai salvata. Per il meteo del mondo di Övi, Övi chiede a Open-Meteo al massimo una volta all’ora il tempo alla tua prima fermata preferita, arrotondata a circa 1 km. Puoi disattivarlo in Aspetto. Anche i tragitti abituali (fermata, direzioni, giorni, fascia oraria) restano solo su questo dispositivo. Per poterti avvisare, l’app consulta in background le partenze di quella fermata solo da 30 minuti prima fino alla fine di una fascia oraria, al massimo circa ogni 5 minuti. Le notifiche vengono create sul dispositivo, senza servizio push.';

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
      'Senza preferiti o se disattivato, il meteo segue la stagione. Per provare, qui puoi scegliere qualsiasi tempo – fino al prossimo avvio dell’app.';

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

  @override
  String get searchHint => 'Cerca una fermata';

  @override
  String get searchClear => 'Cancella';

  @override
  String get searchRecentTitle => 'Cercate di recente';

  @override
  String get searchRecentClear => 'Cancella cronologia';

  @override
  String get searchIdleTitle => 'Dove si va?';

  @override
  String get searchIdleMessage =>
      'Scrivi il nome di una fermata – Övi tiene gli occhi aperti.';

  @override
  String get searchLoading => 'Övi sta cercando …';

  @override
  String get searchNoResultsTitle => 'Nessun risultato';

  @override
  String searchNoResultsMessage(String query) {
    return 'Övi non conosce nessuna fermata per «$query». Forse un errore di battitura?';
  }

  @override
  String get favoriteAdd => 'Aggiungi ai preferiti';

  @override
  String get favoriteRemove => 'Rimuovi dai preferiti';

  @override
  String favoriteAdded(String name) {
    return '$name è ora tra i preferiti';
  }

  @override
  String favoriteRemoved(String name) {
    return '$name rimosso';
  }

  @override
  String get undo => 'Annulla';

  @override
  String get favoritesTitle => 'Le mie fermate';

  @override
  String get favoriteEdit => 'Modifica';

  @override
  String get favoriteEditTitle => 'Modifica preferito';

  @override
  String get favoriteNameLabel => 'Nome personalizzato';

  @override
  String get favoriteIconLabel => 'Simbolo';

  @override
  String get favoriteNoIcon => 'Nessuno';

  @override
  String favoriteOptions(String name) {
    return 'Opzioni per $name';
  }

  @override
  String get favoriteMoveUp => 'Sposta su';

  @override
  String get favoriteMoveDown => 'Sposta giù';

  @override
  String get favoriteAllDepartures => 'Tutte le partenze';

  @override
  String get save => 'Salva';

  @override
  String get cancel => 'Annulla';

  @override
  String get retry => 'Riprova';

  @override
  String get refresh => 'Aggiorna';

  @override
  String get boardLoading => 'Övi recupera le partenze …';

  @override
  String boardUpdatedAt(String time) {
    return 'Aggiornato alle $time';
  }

  @override
  String boardOfflineBanner(String time) {
    return 'Nessuna connessione – stato delle $time.';
  }

  @override
  String get boardEmptyTitle => 'Per ora non parte nulla';

  @override
  String get boardEmptyMessage => 'Övi fa un pisolino. Ripassa più tardi.';

  @override
  String get boardFilteredEmpty => 'Con questo filtro non parte nulla.';

  @override
  String get filterAll => 'Tutti';

  @override
  String get filterReset => 'Reimposta filtro';

  @override
  String get failureOfflineTitle => 'Niente rete';

  @override
  String get failureOfflineMessage =>
      'Övi è senza campo. Controlla la connessione.';

  @override
  String get failureRateLimitedTitle => 'Una breve pausa';

  @override
  String get failureRateLimitedMessage =>
      'Troppe richieste in questo momento. Riprova tra un minuto.';

  @override
  String get failureUnauthorizedTitle => 'Nessun accesso';

  @override
  String get failureUnauthorizedMessage =>
      'L’accesso all’orario è bloccato. Un aggiornamento dell’app risolve il problema.';

  @override
  String get failureServiceTitle => 'Orario non disponibile';

  @override
  String get failureServiceMessage =>
      'Il servizio orario ha dei problemi. Riprova tra poco.';

  @override
  String get failureInvalidTitle => 'Risposta inattesa';

  @override
  String get failureInvalidMessage =>
      'Övi non capisce la risposta dell’orario.';

  @override
  String get failureUnknownTitle => 'Övi si è perso';

  @override
  String get failureUnknownMessage => 'Qualcosa è andato storto. Riprova.';

  @override
  String get departureNow => 'ora';

  @override
  String departureInMinutes(int minutes) {
    return 'tra $minutes′';
  }

  @override
  String get departureCancelled => 'Soppresso';

  @override
  String departureDelay(int minutes) {
    return '+$minutes′';
  }

  @override
  String departureQuay(String quay) {
    return 'Bin. $quay';
  }

  @override
  String departureEdge(String quay) {
    return 'Corsia $quay';
  }

  @override
  String get departureQuayChanged => 'Cambio di binario';

  @override
  String get departureDisruption => 'Perturbazione';

  @override
  String departureSemantics(String mode, String line, String destination) {
    return '$mode $line per $destination';
  }

  @override
  String departureInMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'tra $minutes minuti',
      one: 'tra 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String departureAtLong(String time) {
    return 'alle $time';
  }

  @override
  String departureDelayLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuti di ritardo',
      one: '1 minuto di ritardo',
    );
    return '$_temp0';
  }

  @override
  String departureQuayChangedLong(String quay) {
    return 'Cambio di binario, ora $quay';
  }

  @override
  String get modeTrain => 'Treno';

  @override
  String get modeSbahn => 'Treno regionale';

  @override
  String get modeTram => 'Tram';

  @override
  String get modeBus => 'Bus';

  @override
  String get modeShip => 'Battello';

  @override
  String get modeCablecar => 'Funivia';

  @override
  String get modeFunicular => 'Funicolare';

  @override
  String get modeCogwheel => 'Ferrovia a cremagliera';

  @override
  String get modeMetro => 'Metropolitana';

  @override
  String get modeOther => 'Altro';

  @override
  String get demoBanner =>
      'Orario demo: Övi mostra partenze inventate perché questa versione non ha accesso all’API dell’orario.';

  @override
  String get nearbyTitle => 'Nelle vicinanze';

  @override
  String get nearbyEntrySubtitle => 'Le fermate intorno a te';

  @override
  String get nearbyIntroTitle => 'Cosa parte qui vicino?';

  @override
  String get nearbyIntroMessage =>
      'Per questo Övi ha bisogno della tua posizione – solo ora e solo finché l’app è aperta. Viene arrotondata a circa 100 m prima di essere inviata all’orario e non viene salvata da nessuna parte.';

  @override
  String get nearbyIntroAllow => 'Usa la mia posizione';

  @override
  String get nearbyLocating => 'Övi si guarda intorno …';

  @override
  String get nearbyEmptyTitle => 'Nessuna fermata all’orizzonte';

  @override
  String get nearbyEmptyMessage =>
      'Nemmeno in un raggio di 5 km Övi ha trovato qualcosa. Cerca piuttosto la fermata per nome.';

  @override
  String get nearbyDeniedTitle => 'Niente posizione, niente radar';

  @override
  String get nearbyDeniedMessage =>
      'Senza il tuo permesso, Övi non trova fermate nelle vicinanze. La ricerca per nome funziona comunque.';

  @override
  String get nearbyDeniedForeverMessage =>
      'L’accesso alla posizione è disattivato. Puoi consentirlo nelle impostazioni – meglio «solo durante l’uso».';

  @override
  String get nearbyAskAgain => 'Chiedi di nuovo';

  @override
  String get nearbyOpenSettings => 'Apri le impostazioni';

  @override
  String get nearbyServiceOffTitle => 'I servizi di localizzazione sono spenti';

  @override
  String get nearbyServiceOffMessage =>
      'Attiva i servizi di localizzazione e riprova.';

  @override
  String get nearbyUnavailableTitle => 'Övi non ti trova';

  @override
  String get nearbyUnavailableMessage =>
      'Al momento non è stato possibile determinare la tua posizione. All’aperto spesso funziona meglio.';

  @override
  String get nearbyApproximate =>
      'Posizione approssimativa: le distanze possono essere imprecise.';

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
    return '$minutes min a piedi';
  }

  @override
  String nearbyStopSemantics(String name, String distance, String walk) {
    return '$name, a $distance, $walk';
  }

  @override
  String nearbyRadarSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Radar: $count fermate nelle vicinanze',
      one: 'Radar: 1 fermata nelle vicinanze',
      zero: 'Radar: nessuna fermata trovata',
    );
    return '$_temp0';
  }

  @override
  String weatherTemperature(int temp) {
    return '$temp°';
  }

  @override
  String weatherBadgeSemantics(String condition, int temp, String place) {
    return 'Meteo a $place: $condition, $temp gradi';
  }

  @override
  String weatherBadgeSemanticsNoTemp(String condition, String place) {
    return 'Meteo a $place: $condition';
  }

  @override
  String get appearanceLiveWeather => 'Meteo reale';

  @override
  String get appearanceLiveWeatherHint =>
      'Ogni ora per la tua prima fermata preferita, arrotondata a circa 1 km.';

  @override
  String get aboutWeatherSource =>
      'Dati meteo: Open-Meteo.com (CC BY 4.0), con i modelli di MeteoSvizzera';

  @override
  String get disruptionActive => 'In corso';

  @override
  String disruptionActiveUntil(String when) {
    return 'In corso · fino a $when';
  }

  @override
  String disruptionPlannedFrom(String when) {
    return 'Previsto da $when';
  }

  @override
  String disruptionToday(String time) {
    return 'oggi $time';
  }

  @override
  String disruptionTomorrow(String time) {
    return 'domani $time';
  }

  @override
  String get disruptionCauseConstruction => 'Lavori';

  @override
  String get disruptionCauseWeather => 'Meteo';

  @override
  String get disruptionCauseTechnical => 'Guasto tecnico';

  @override
  String get disruptionCauseAccident => 'Incidente';

  @override
  String get disruptionCauseEvent => 'Manifestazione';

  @override
  String get disruptionCauseOther => 'Perturbazione';

  @override
  String get disruptionPlanned => 'Pianificato';

  @override
  String get disruptionUnplanned => 'Imprevisto';

  @override
  String get disruptionReason => 'Motivo';

  @override
  String get disruptionConsequence => 'Cosa significa?';

  @override
  String get disruptionRecommendation => 'Raccomandazione';

  @override
  String get disruptionDescription => 'Dettagli';

  @override
  String get disruptionDuration => 'Durata';

  @override
  String get disruptionLines => 'Linee interessate';

  @override
  String get disruptionStops => 'Fermate interessate';

  @override
  String disruptionMoreStops(int count) {
    return '+$count altre';
  }

  @override
  String disruptionAffects(String names) {
    return 'Riguarda $names';
  }

  @override
  String get disruptionOpenHint => 'Dettagli della perturbazione';

  @override
  String get disruptionsNoFavoritesTitle => 'Ancora niente da osservare';

  @override
  String get disruptionsNoFavoritesMessage =>
      'Salva le fermate tra i preferiti e Övi ti segnalerà qui le perturbazioni sui tuoi tragitti.';

  @override
  String get disruptionsSourceHint =>
      'Övi mostra gli avvisi relativi alle prossime partenze delle tue fermate preferite.';

  @override
  String get disruptionsLoading => 'Övi cerca perturbazioni …';

  @override
  String disruptionsBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perturbazioni',
      one: '1 perturbazione',
    );
    return '$_temp0';
  }

  @override
  String get disruptionResolved => 'Risolto';

  @override
  String get disruptionResolvedMessage => 'Övi viaggia di nuovo normalmente.';

  @override
  String disruptionAffected(String names) {
    return 'Riguardava $names';
  }

  @override
  String get disruptionDismiss => 'Nascondi';

  @override
  String get filterDirections => 'Direzione';

  @override
  String filterDirectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count direzioni',
      one: '1 direzione',
    );
    return '$_temp0';
  }

  @override
  String get directionSheetTitle => 'In che direzione vai?';

  @override
  String get directionSheetHint =>
      'Övi mostrerà solo queste partenze. Per un preferito la scelta vale anche per la scheda e il widget.';

  @override
  String directionTo(String destination) {
    return 'Direzione $destination';
  }

  @override
  String directionAlso(String destinations) {
    return 'anche: $destinations';
  }

  @override
  String get directionNotNow => 'Al momento nessuna partenza';

  @override
  String get directionAll => 'Tutte le direzioni';

  @override
  String get directionDone => 'Fatto';

  @override
  String directionSemantics(String line, String destination) {
    return 'Linea $line direzione $destination';
  }

  @override
  String get moreRoutines => 'Tragitti abituali';

  @override
  String get moreRoutinesSubtitle =>
      'Övi controlla per te che tutto sia puntuale';

  @override
  String get routinesEmptyTitle => 'Ancora nessun tragitto';

  @override
  String get routinesEmptyMessage =>
      'Apri il tabellone della tua fermata, scegli la direzione e tocca «Salva come tragitto».';

  @override
  String get routineNew => 'Nuovo tragitto';

  @override
  String get routineEditTitle => 'Modifica tragitto';

  @override
  String get routinePickStop => 'Per quale fermata?';

  @override
  String get routineSearchStop => 'Cerca un’altra fermata';

  @override
  String get boardSaveRoutine => 'Salva come tragitto';

  @override
  String get routineNameLabel => 'Nome (facoltativo)';

  @override
  String get routineDays => 'Giorni';

  @override
  String get routineTime => 'Fascia oraria';

  @override
  String routineFrom(String time) {
    return 'Dalle $time';
  }

  @override
  String routineUntil(String time) {
    return 'Fino alle $time';
  }

  @override
  String get routineTimeInvalid => 'La fine deve essere dopo l’inizio.';

  @override
  String get routineDaysEmpty => 'Scegli almeno un giorno.';

  @override
  String get routineDirections => 'Linee e direzioni';

  @override
  String get routineAllDepartures => 'Tutte le partenze';

  @override
  String get routineChange => 'Modifica';

  @override
  String get routineNotify => 'Notifiche';

  @override
  String get routineNotifySubtitle =>
      'In caso di soppressione, cambio di binario, perturbazione o ritardo';

  @override
  String routineDelayThreshold(int minutes) {
    return 'Segnala ritardi da $minutes min';
  }

  @override
  String get routineSaved => 'Tragitto salvato';

  @override
  String get routineDelete => 'Elimina tragitto';

  @override
  String get routineDeleted => 'Tragitto eliminato';

  @override
  String get routineWorkdays => 'lu–ve';

  @override
  String get routineEveryDay => 'Ogni giorno';

  @override
  String routineSummary(String days, String from, String until) {
    return '$days · $from–$until';
  }

  @override
  String get routinePauseToday => 'Oggi no';

  @override
  String get routinePausedToday => 'In pausa oggi';

  @override
  String get routineResume => 'Riprendi';

  @override
  String routineSoon(String time) {
    return 'Tra poco · dalle $time';
  }

  @override
  String routineActive(String time) {
    return 'In viaggio fino alle $time';
  }

  @override
  String get routineLightGreen => 'Tutto puntuale';

  @override
  String get routineLightYellow => 'Ritardo o modifica';

  @override
  String get routineLightRed => 'Soppressione o perturbazione';

  @override
  String get routineLightUnknown => 'Nessuna partenza corrispondente';

  @override
  String get routinesTodayTitle => 'I tuoi tragitti';

  @override
  String routineOptions(String name) {
    return 'Opzioni per $name';
  }

  @override
  String routineAlertTrip(String line, String destination, String time) {
    return '$line per $destination, $time';
  }

  @override
  String routineAlertCancelled(String trip) {
    return '$trip è soppresso.';
  }

  @override
  String routineAlertDelay(String trip, int minutes) {
    return '$trip: $minutes min di ritardo';
  }

  @override
  String routineAlertQuay(String trip, String quay) {
    return '$trip parte ora dal binario/marciapiede $quay.';
  }

  @override
  String get notificationChannelDescription =>
      'Soppressioni, ritardi e perturbazioni dei tuoi tragitti';

  @override
  String get routineNotifyDenied =>
      'Le notifiche sono disattivate. Puoi consentirle nelle impostazioni di sistema – lo stato resta visibile in «Oggi».';

  @override
  String get onboardingSkip => 'Salta';

  @override
  String get onboardingNext => 'Avanti';

  @override
  String get onboardingDone => 'Si parte';

  @override
  String onboardingStep(int step, int total) {
    return 'Passo $step di $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Ciao, sono Övi!';

  @override
  String get onboardingWelcomeMessage =>
      'Ti mostro le prossime partenze, ti avviso in caso di perturbazioni e ti dico se il tuo tram è puntuale. Senza account, senza pubblicità, senza tracciamento.';

  @override
  String get onboardingStopTitle => 'Dove sali?';

  @override
  String get onboardingStopMessage =>
      'Salva la tua fermata come preferita. Vedrai le sue partenze subito in «Oggi» e nel widget – se vuoi, solo nella tua direzione.';

  @override
  String get onboardingSearch => 'Cerca fermata';

  @override
  String get onboardingNearby => 'Nelle vicinanze';

  @override
  String get onboardingRoutineTitle => 'Övi veglia su di te';

  @override
  String get onboardingRoutineMessage =>
      'Crea un tragitto abituale, ad es. lu–ve alle 7:15 direzione Berna. Övi si fa sentire solo se qualcosa non va. Chiedo il permesso per le notifiche solo quando salvi un tragitto.';

  @override
  String get routineQuietTitle => 'Ore di quiete';

  @override
  String routineQuietSubtitle(String from, String until) {
    return 'Nessuna notifica dalle $from alle $until';
  }

  @override
  String get routineQuietOff => 'Notifiche a qualsiasi ora';

  @override
  String get routineQuietChange => 'Modifica orari';

  @override
  String get privacyContactTitle => 'Responsabile';

  @override
  String get privacyCountry => 'Svizzera';

  @override
  String get privacyFull => 'Informativa completa sulla privacy';

  @override
  String get privacyImprint => 'Note legali';

  @override
  String get privacyMail => 'Scrivi un’e-mail';

  @override
  String linkOpenFailed(String url) {
    return 'Impossibile aprire il link: $url';
  }

  @override
  String get searchModeStops => 'Fermata';

  @override
  String get searchModeJourney => 'Collegamento';

  @override
  String get journeyFrom => 'Da';

  @override
  String get journeyTo => 'A';

  @override
  String get journeyPickFrom => 'Scegli la partenza';

  @override
  String get journeyPickTo => 'Scegli la destinazione';

  @override
  String get journeySwap => 'Inverti partenza e destinazione';

  @override
  String get journeyHere => 'La mia posizione';

  @override
  String get journeyHereHint =>
      'Determinata solo per questa ricerca, arrotondata a circa 100 m';

  @override
  String get journeyFavorites => 'Preferiti';

  @override
  String get journeyRecent => 'Cercate di recente';

  @override
  String get journeyNow => 'Ora';

  @override
  String get journeyTimeTitle => 'Quando?';

  @override
  String get journeyDeparture => 'Partenza';

  @override
  String get journeyArrival => 'Arrivo';

  @override
  String get journeyToday => 'Oggi';

  @override
  String get journeyTomorrow => 'Domani';

  @override
  String get journeyApply => 'Applica';

  @override
  String get journeyIdleTitle => 'Dove vai?';

  @override
  String get journeyIdleMessage =>
      'Scegli partenza e destinazione – Övi ti cerca i collegamenti migliori.';

  @override
  String get journeySame => 'Partenza e destinazione coincidono.';

  @override
  String get journeyNoneTitle => 'Nessun collegamento trovato';

  @override
  String get journeyNoneMessage => 'Prova un altro orario o un’altra fermata.';

  @override
  String get journeyLoading => 'Övi cerca collegamenti …';

  @override
  String get journeyLater => 'Collegamenti successivi';

  @override
  String get journeyDisrupted => 'Perturbazione su questo collegamento';

  @override
  String get journeyBroken => 'Una parte è soppressa';

  @override
  String get journeyDetailTitle => 'Il tuo collegamento';

  @override
  String get journeySaveRoutine => 'Salva come tragitto abituale';

  @override
  String get journeyLocationTitle => 'Övi non ti trova';

  @override
  String get journeyLocationMessage =>
      'Senza posizione Övi ha bisogno di una fermata come partenza. Puoi consentire l’accesso nelle impostazioni.';

  @override
  String journeyDepartAt(String time) {
    return 'Partenza $time';
  }

  @override
  String journeyArriveAt(String time) {
    return 'Arrivo $time';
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
      other: '$count cambi',
      one: '1 cambio',
      zero: 'diretto',
    );
    return '$_temp0';
  }

  @override
  String journeyWalk(int minutes) {
    return '$minutes min a piedi';
  }

  @override
  String journeyDirection(String destination) {
    return 'Direzione $destination';
  }

  @override
  String journeySummary(
    String departure,
    String arrival,
    String duration,
    String transfers,
  ) {
    return 'Partenza $departure, arrivo $arrival, $duration, $transfers';
  }

  @override
  String journeyRoutineName(String destination) {
    return 'Verso $destination';
  }

  @override
  String get disruptionsSwissTitle => 'Tutta la Svizzera';

  @override
  String get disruptionsSwissFilter => 'Filtra per linea o fermata';

  @override
  String get disruptionsSwissSource =>
      'Fonte: informazioni sugli eventi dei trasporti pubblici svizzeri (SIRI-SX), aggiornate circa ogni 5 minuti.';

  @override
  String get disruptionsSwissUnavailableTitle =>
      'Servizio perturbazioni non disponibile';

  @override
  String get disruptionsSwissUnavailableMessage =>
      'Vedi comunque le perturbazioni alle tue fermate preferite.';

  @override
  String get disruptionsSwissNoMatch => 'Nessuna perturbazione corrispondente';

  @override
  String disruptionsSwissCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perturbazioni',
      one: '1 perturbazione',
      zero: 'Nessuna perturbazione',
    );
    return '$_temp0';
  }
}
