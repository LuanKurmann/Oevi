import 'package:oevi/features/stops/domain/stop.dart';

/// Verfeinert die Verkehrsmittel einer Haltestelle mit denen ihrer
/// Abfahrten ([seen]).
///
/// Hintergrund (Echtdaten, ADR 0007): Die Haltestellensuche meldet
/// Zahnrad- und Standseilbahnen als „Luftseilbahn“, erst die Abfahrten
/// kennen den genauen Typ. Darum:
/// - „Luftseilbahn“ wird ersetzt, wenn die Abfahrten keine Luftseilbahn,
///   aber eine Zahnrad- oder Standseilbahn zeigen;
/// - neue Verkehrsmittel aus den Abfahrten kommen hinten dazu (z. B. S-Bahn
///   in Zürich HB);
/// - nichts wird entfernt, die Tafel zeigt ja nur die nächsten Abfahrten.
List<TransitMode> refineModes(
  List<TransitMode> known,
  Iterable<TransitMode> seen,
) {
  final observed = {
    for (final m in seen)
      if (m != TransitMode.other) m,
  };
  if (observed.isEmpty) return known;
  final mountain = [
    for (final m in const [TransitMode.cogwheel, TransitMode.funicular])
      if (observed.contains(m)) m,
  ];
  final replaceCablecar =
      !observed.contains(TransitMode.cablecar) && mountain.isNotEmpty;
  final result = <TransitMode>[];
  for (final m in known) {
    final next = m == TransitMode.cablecar && replaceCablecar ? mountain : [m];
    for (final n in next) {
      if (!result.contains(n)) result.add(n);
    }
  }
  for (final m in observed) {
    if (!result.contains(m)) result.add(m);
  }
  return result;
}

/// Dieselbe Haltestelle mit anderen Verkehrsmitteln.
Stop withModes(Stop stop, List<TransitMode> modes) => Stop(
  id: stop.id,
  name: stop.name,
  latitude: stop.latitude,
  longitude: stop.longitude,
  modes: modes,
);
