/// Verkehrsmittel, wie Övi sie darstellt (je eigenes Piktogramm).
enum TransportMode {
  /// Fernverkehr und Regionalzüge.
  train,

  /// S-Bahn.
  sbahn,

  /// Tram.
  tram,

  /// Bus, Trolleybus, Überlandbus.
  bus,

  /// Schiff und Fähre.
  ship,

  /// Luftseilbahn, Gondel, Sessellift.
  cablecar,

  /// Standseilbahn.
  funicular,

  /// Zahnradbahn.
  cogwheel,

  /// Metro (z. B. Lausanne).
  metro,

  /// Unbekannt oder nicht zuordenbar.
  other;

  /// Leitet das Verkehrsmittel aus den OJP-Angaben ab.
  ///
  /// [ptMode] ist der OJP-`PtMode` (z. B. `rail`, `tram`), [submode] der
  /// SIRI-Untermodus (z. B. `suburbanRailway`), [shortName] die Kurzbezeichnung
  /// (z. B. `S`, `IC`).
  static TransportMode fromOjp({
    required String? ptMode,
    String? submode,
    String? shortName,
  }) {
    final mode = ptMode?.trim().toLowerCase();
    final sub = submode?.trim().toLowerCase() ?? '';
    final short = shortName?.trim().toUpperCase() ?? '';

    switch (mode) {
      case 'rail':
        if (sub.contains('rackandpinion')) return TransportMode.cogwheel;
        if (sub.contains('suburban') || short == 'S' || short == 'SN') {
          return TransportMode.sbahn;
        }
        return TransportMode.train;
      case 'suburbanrail':
      case 'urbanrail':
        return TransportMode.sbahn;
      case 'tram':
        return TransportMode.tram;
      case 'bus':
      case 'coach':
      case 'trolleybus':
        return TransportMode.bus;
      case 'water':
      case 'ferry':
        return TransportMode.ship;
      case 'telecabin':
      case 'cableway':
        return TransportMode.cablecar;
      case 'funicular':
        return TransportMode.funicular;
      case 'metro':
      case 'underground':
        return TransportMode.metro;
      default:
        return TransportMode.other;
    }
  }
}
