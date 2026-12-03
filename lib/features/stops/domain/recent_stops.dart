import 'package:oevi/features/stops/domain/stop.dart';

/// Höchstzahl der gemerkten Suchen.
const int maxRecentStops = 8;

/// Setzt [stop] an den Anfang des Verlaufs (ohne Duplikate, begrenzt).
List<Stop> pushRecent(List<Stop> recent, Stop stop) => [
  stop,
  ...recent.where((s) => s.id != stop.id),
].take(maxRecentStops).toList(growable: false);
