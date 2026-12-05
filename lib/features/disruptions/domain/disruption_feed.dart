import 'package:oevi/core/result.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';

/// Eine Meldung aus dem schweizweiten Störungsdienst (SIRI-SX über den
/// Övi-Server) mit den Kennungen der betroffenen Haltestellen.
typedef NetworkDisruption = ({Disruption disruption, Set<String> stopRefs});

/// Stand des schweizweiten Störungsdiensts.
typedef NetworkDisruptions = ({
  bool available,
  DateTime? updatedAt,
  List<NetworkDisruption> items,
});

/// Quelle der schweizweiten Störungen.
abstract interface class DisruptionFeed {
  /// Meldungen zu [stops] (Haltestellen-Kennungen); leer = alle.
  Future<Result<NetworkDisruptions>> fetch({
    required String language,
    Set<String> stops = const {},
  });
}

/// Betrifft die Meldung die Haltestelle [stopId]? Gilt auch für ihre
/// Kanten (`ch:1:sloid:90014:0:4` gehört zu `ch:1:sloid:90014`).
bool affectsStop(NetworkDisruption n, String stopId) =>
    n.stopRefs.any((r) => r == stopId || r.startsWith('$stopId:'));

/// Ordnet Meldungen den Favoriten zu, deren Haltestelle betroffen ist.
List<(Favorite, Disruption)> matchFavorites(
  List<Favorite> favorites,
  List<NetworkDisruption> items,
) => [
  for (final n in items)
    for (final f in favorites)
      if (affectsStop(n, f.stop.id)) (f, n.disruption),
];
