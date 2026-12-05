import 'package:oevi/features/stops/domain/stop.dart';

/// Pfade der App. Deutsch, da sie nie sichtbar sind, aber gut lesbar im Code.
abstract final class Routes {
  static const today = '/heute';
  static const welcome = '/willkommen';
  static const search = '/suchen';
  static const nearby = '/suchen/naehe';
  static const disruptions = '/stoerungen';
  static const more = '/mehr';
  static const routines = '/mehr/routinen';
  static const appearance = '/mehr/darstellung';
  static const privacy = '/mehr/datenschutz';
  static const about = '/mehr/ueber';

  /// Unterpfad der Abfahrtstafel (unter „Heute“ und „Suchen“).
  static const stopSegment = 'haltestelle/:id';

  /// Tafel von [stop] im Tab „Heute“.
  static String todayStop(Stop stop) => _stop(today, stop);

  /// Tafel von [stop] im Tab „Suchen“.
  static String searchStop(Stop stop) => _stop(search, stop);

  static String _stop(String base, Stop stop) => Uri(
    path: '$base/haltestelle/${Uri.encodeComponent(stop.id)}',
    queryParameters: {'name': stop.name},
  ).toString();
}
