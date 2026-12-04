import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/stops/domain/stop.dart';

/// Version des Snapshot-Formats (siehe `docs/widget_snapshot.schema.json`).
const int widgetSnapshotVersion = 1;

/// Höchstens so viele Favoriten bzw. Abfahrten je Favorit landen im
/// Snapshot (das grosse Widget zeigt 6, der Rest überbrückt die Zeit bis
/// zur nächsten Aktualisierung).
const int widgetMaxFavorites = 8;
const int widgetMaxDepartures = 10;

/// Baut den kompakten Snapshot für die Homescreen-Widgets.
///
/// Enthält nur, was das Widget zeigt: keine Kennungen von Fahrten, keine
/// Standorte. Zeiten sind absolut (UTC); das Widget blendet abgefahrene
/// Kurse selbst aus und zählt die nächste Abfahrt ohne Netz herunter.
Map<String, Object?> buildWidgetSnapshot({
  required List<Favorite> favorites,
  required DepartureBoard? Function(String stopId) boardFor,
  required DateTime now,
  String? language,
}) => {
  'v': widgetSnapshotVersion,
  'generatedAt': _iso(now),
  'lang': ?language,
  'favorites': [
    for (final f in favorites.take(widgetMaxFavorites))
      _favorite(f, boardFor(f.id), now),
  ],
};

Map<String, Object?> _favorite(
  Favorite f,
  DepartureBoard? board,
  DateTime now,
) {
  final upcoming = board?.upcoming(now);
  final active = upcoming?.disruptions
      .where((d) => d.isActiveAt(now.toUtc()))
      .firstOrNull;
  return {
    'id': f.id,
    'title': f.title,
    'stopName': f.stop.name,
    'emoji': ?f.emoji,
    if (board != null) 'updatedAt': _iso(board.fetchedAt),
    'stale': board?.isStale ?? true,
    if (active != null)
      'disruption': {'title': active.title, 'severe': active.severe},
    'departures': [
      for (final d
          in f.filter
              .apply(upcoming?.departures ?? const [])
              .take(widgetMaxDepartures))
        _departure(d),
    ],
  };
}

Map<String, Object?> _departure(Departure d) => {
  'line': d.line,
  'mode': d.mode.name,
  'color': widgetModeColor(d.mode),
  'destination': d.destination,
  'planned': _iso(d.plannedTime),
  'time': _iso(d.effectiveTime),
  if (d.delayMinutes > 0) 'delay': d.delayMinutes,
  if (d.cancelled) 'cancelled': true,
  'quay': ?d.quay,
  if (d.quayChanged) 'quayChanged': true,
  if (d.hasDisruption) 'disruption': true,
};

/// Farbe des Linien-Schilds als `#RRGGBB` (aus den Design-Tokens, damit
/// die nativen Widgets keine eigene Farbtabelle brauchen).
String widgetModeColor(TransitMode mode) {
  final color = switch (mode) {
    TransitMode.train => OeviModeColors.train,
    TransitMode.sbahn => OeviModeColors.sbahn,
    TransitMode.tram => OeviModeColors.tram,
    TransitMode.bus => OeviModeColors.bus,
    TransitMode.ship => OeviModeColors.ship,
    TransitMode.cablecar => OeviModeColors.cablecar,
    TransitMode.funicular => OeviModeColors.funicular,
    TransitMode.cogwheel => OeviModeColors.cogwheel,
    TransitMode.metro => OeviModeColors.metro,
    TransitMode.other => OeviPalette.rail,
  };
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

String _iso(DateTime t) => t.toUtc().toIso8601String();
