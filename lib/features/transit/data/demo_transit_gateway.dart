import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_repository.dart';
import 'package:oevi/features/nearby/domain/nearby_stop.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/name_matching.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/data/demo_disruptions.dart';
import 'package:oevi/features/transit/domain/transit_gateway.dart';

/// Simulierte Haltestellen und Abfahrten für Builds ohne Fahrplan-Zugang
/// (kein API-Key). Alles ist erfunden, aber plausibel und deterministisch:
/// gleiche Uhrzeit → gleiche Tafel. Zwischen 1 und 5 Uhr fährt nichts.
class DemoTransitGateway implements TransitGateway {
  new({
    required this._clock,
    this.latency = const Duration(milliseconds: 350),
    this.language = 'de',
  });

  /// Sprache der Demo-Störungsmeldungen.
  final String language;

  final DateTime Function() _clock;

  /// Künstliche Wartezeit, damit Ladezustände sichtbar werden.
  final Duration latency;

  /// Alle Demo-Haltestellen.
  static List<Stop> get stops => [for (final s in _stops) s.stop];

  @override
  Future<Result<List<Stop>>> searchStops(String query) async {
    await _wait();
    final scored = <(int, int, Stop)>[
      for (final (i, s) in _stops.indexed)
        if (matchScore(s.stop.name, query) case final score?)
          (score, i, s.stop),
    ]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
    return Result.ok([for (final (_, _, s) in scored.take(10)) s]);
  }

  /// Demo-Haltestellen im Umkreis, nach Entfernung sortiert. Liegt keine
  /// im Umkreis (der Demo-Fahrplan kennt nur 15 Haltestellen), kommen die
  /// sechs nächsten – so lässt sich „In der Nähe“ überall ausprobieren.
  @override
  Future<Result<List<Stop>>> stopsNear(
    GeoPoint position, {
    int radiusMeters = 1000,
  }) async {
    await _wait();
    final ranked = rankNearby(position, [for (final s in _stops) s.stop]);
    final inside = ranked.where((n) => n.distanceMeters <= radiusMeters);
    final hits = inside.isNotEmpty ? inside : ranked.take(6);
    return Result.ok([for (final n in hits) n.stop]);
  }

  @override
  Future<Result<StopDepartures>> departures(String stopId) async {
    await _wait();
    final stop = _stops.where((s) => s.stop.id == stopId).firstOrNull;
    if (stop == null) return const Result.ok((departures: [], disruptions: []));
    final now = _clock();
    return Result.ok((
      departures: departuresAt(stop, now),
      disruptions: demoDisruptions(stopId, now, language),
    ));
  }

  Future<void> _wait() =>
      latency == Duration.zero ? Future.value() : Future.delayed(latency);

  /// Tafel von [stop] zum Zeitpunkt [now] (sichtbar für Tests).
  static List<Departure> departuresAt(DemoStop stop, DateTime now) {
    final disruptions = demoDisruptions(stop.stop.id, now, 'de');
    final local = now.toLocal();
    final dayStart = DateTime(local.year, local.month, local.day);
    final from = now.subtract(const Duration(minutes: 1));
    final until = now.add(const Duration(minutes: 150));
    final result = <Departure>[];
    for (final line in stop.lines) {
      for (final (dir, destination) in line.destinations.indexed) {
        final offset = line.offset + dir * line.headway / 2;
        final first =
            ((from.difference(dayStart).inSeconds / 60 - offset) / line.headway)
                .floor();
        for (var k = first; ; k++) {
          final minute = offset + k * line.headway;
          final planned = dayStart.add(
            Duration(seconds: (minute * 60).round()),
          );
          if (planned.isAfter(until)) break;
          if (_isNightBreak(planned)) continue;
          final seed = _hash('${stop.stop.id}|${line.name}|$dir|$k|$dayStart');
          final affecting = [
            for (final d in disruptions)
              if (d.lines.contains(line.name) && d.isActiveAt(planned.toUtc()))
                d.id,
          ];
          final dep = _departure(
            stop,
            line,
            dir,
            destination,
            planned,
            seed,
            affecting,
          );
          if (!dep.hasLeft(now)) result.add(dep);
        }
      }
    }
    result.sort((a, b) => a.effectiveTime.compareTo(b.effectiveTime));
    return result.take(30).toList(growable: false);
  }

  static bool _isNightBreak(DateTime t) {
    final h = t.toLocal().hour;
    return h >= 1 && h < 5;
  }

  static Departure _departure(
    DemoStop stop,
    DemoLine line,
    int dir,
    String destination,
    DateTime planned,
    int seed,
    List<String> disruptionIds,
  ) {
    final roll = seed % 100;
    final quay = line.quays.isEmpty
        ? null
        : line.quays[dir % line.quays.length];
    final delaySeconds = switch (roll) {
      < 62 => (seed ~/ 100) % 40, // pünktlich, ein paar Sekunden
      < 84 => 60 + (seed ~/ 100) % 200, // 1–4 Minuten
      < 93 => 300 + (seed ~/ 100) % 420, // 5–11 Minuten
      _ => 0,
    };
    final cancelled = roll >= 97;
    final quayChange = roll >= 93 && roll < 97 && quay != null;
    return Departure(
      id: '${stop.stop.id}|${line.name}|$dir|${planned.toUtc().toIso8601String()}',
      line: line.name,
      mode: line.mode,
      destination: destination,
      direction: dir == 0 ? 'H' : 'R',
      plannedTime: planned.toUtc(),
      estimatedTime: cancelled
          ? null
          : planned.toUtc().add(Duration(seconds: delaySeconds)),
      plannedQuay: quay,
      estimatedQuay: quayChange ? _otherQuay(quay) : null,
      cancelled: cancelled,
      disruptionIds: disruptionIds,
    );
  }

  static String _otherQuay(String quay) {
    final n = int.tryParse(quay);
    return n == null ? (quay == 'A' ? 'B' : 'A') : '${n + 1}';
  }

  /// Stabiler Hash (FNV-1a), unabhängig vom Dart-`hashCode`.
  static int _hash(String s) {
    var h = 0x811c9dc5;
    for (final c in s.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0x7fffffff;
    }
    return h;
  }
}

/// Eine Linie an einer Demo-Haltestelle.
final class DemoLine {
  const new(
    this.name,
    this.mode,
    this.destinations, {
    required this.headway,
    this.offset = 0,
    this.quays = const [],
  });

  final String name;
  final TransitMode mode;

  /// Ziele je Richtung.
  final List<String> destinations;

  /// Takt in Minuten.
  final double headway;

  /// Erste Abfahrt nach Mitternacht in Minuten.
  final double offset;

  /// Gleise bzw. Kanten je Richtung.
  final List<String> quays;
}

/// Eine Demo-Haltestelle mit ihren Linien.
final class DemoStop {
  const new(this.stop, this.lines);
  final Stop stop;
  final List<DemoLine> lines;

  /// Demo-Haltestelle mit [id] (für Tests).
  static DemoStop byId(String id) => _stops.firstWhere((s) => s.stop.id == id);
}

const TransitMode _t = TransitMode.train;
const TransitMode _s = TransitMode.sbahn;
const TransitMode _tram = TransitMode.tram;
const TransitMode _bus = TransitMode.bus;

const _stops = <DemoStop>[
  DemoStop(
    Stop(
      id: '8503000',
      name: 'Zürich HB',
      latitude: 47.378,
      longitude: 8.540,
      modes: [_t, _s, _tram, _bus],
    ),
    [
      DemoLine(
        'IC 1',
        _t,
        ['St. Gallen', 'Genève-Aéroport'],
        headway: 30,
        offset: 7,
        quays: ['33', '31'],
      ),
      DemoLine(
        'IR 36',
        _t,
        ['Basel SBB', 'Zürich Flughafen'],
        headway: 30,
        offset: 19,
        quays: ['16', '15'],
      ),
      DemoLine(
        'S3',
        _s,
        ['Wetzikon', 'Aarau'],
        headway: 30,
        offset: 2,
        quays: ['41', '42'],
      ),
      DemoLine(
        'S8',
        _s,
        ['Winterthur', 'Pfäffikon SZ'],
        headway: 30,
        offset: 13,
        quays: ['22', '21'],
      ),
      DemoLine(
        '4',
        _tram,
        ['Tiefenbrunnen', 'Werdhölzli'],
        headway: 7.5,
        offset: 1,
        quays: ['A', 'B'],
      ),
      DemoLine(
        '11',
        _tram,
        ['Rehalp', 'Auzelg'],
        headway: 7.5,
        offset: 4,
        quays: ['C', 'D'],
      ),
      DemoLine(
        '31',
        _bus,
        ['Hegibachplatz', 'Schlieren'],
        headway: 10,
        offset: 3,
        quays: ['F', 'G'],
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: '8507000',
      name: 'Bern',
      latitude: 46.949,
      longitude: 7.439,
      modes: [_t, _s, _tram, _bus],
    ),
    [
      DemoLine(
        'IC 1',
        _t,
        ['Zürich HB', 'Genève-Aéroport'],
        headway: 30,
        offset: 4,
        quays: ['7', '8'],
      ),
      DemoLine(
        'IC 61',
        _t,
        ['Interlaken Ost', 'Basel SBB'],
        headway: 30,
        offset: 21,
        quays: ['6', '5'],
      ),
      DemoLine(
        'S1',
        _s,
        ['Thun', 'Fribourg/Freiburg'],
        headway: 30,
        offset: 11,
        quays: ['13', '14'],
      ),
      DemoLine(
        '9',
        _tram,
        ['Wankdorf Bahnhof', 'Wabern'],
        headway: 8,
        offset: 2,
        quays: ['A', 'B'],
      ),
      DemoLine(
        '10',
        _bus,
        ['Ostermundigen', 'Köniz Schliern'],
        headway: 10,
        offset: 6,
        quays: ['C', 'D'],
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: '8500010',
      name: 'Basel SBB',
      latitude: 47.547,
      longitude: 7.590,
      modes: [_t, _s, _tram],
    ),
    [
      DemoLine(
        'IC 3',
        _t,
        ['Chur', 'Zürich HB'],
        headway: 30,
        offset: 3,
        quays: ['9', '10'],
      ),
      DemoLine(
        'IR 26',
        _t,
        ['Erstfeld', 'Luzern'],
        headway: 60,
        offset: 33,
        quays: ['12'],
      ),
      DemoLine(
        'S1',
        _s,
        ['Frick', 'Laufen'],
        headway: 30,
        offset: 17,
        quays: ['3', '4'],
      ),
      DemoLine(
        '8',
        _tram,
        ['Weil am Rhein', 'Neuweilerstrasse'],
        headway: 7.5,
        offset: 5,
        quays: ['A', 'B'],
      ),
      DemoLine(
        '2',
        _tram,
        ['Eglisee', 'Binningen'],
        headway: 7.5,
        offset: 2,
        quays: ['C', 'D'],
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: '8505000',
      name: 'Luzern',
      latitude: 47.050,
      longitude: 8.310,
      modes: [_t, _s, _bus],
    ),
    [
      DemoLine(
        'IR 70',
        _t,
        ['Zürich HB', 'Zürich HB'],
        headway: 30,
        offset: 10,
        quays: ['7'],
      ),
      DemoLine(
        'IC 2',
        _t,
        ['Lugano', 'Lugano'],
        headway: 60,
        offset: 18,
        quays: ['5'],
      ),
      DemoLine(
        'S1',
        _s,
        ['Baar Lindenpark', 'Sursee'],
        headway: 30,
        offset: 24,
        quays: ['12', '14'],
      ),
      DemoLine(
        '1',
        _bus,
        ['Kriens', 'Ebikon'],
        headway: 6,
        offset: 1,
        quays: ['A', 'B'],
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: '8501008',
      name: 'Genève',
      latitude: 46.210,
      longitude: 6.142,
      modes: [_t, _s, _tram],
    ),
    [
      DemoLine(
        'IC 1',
        _t,
        ['St. Gallen', 'Genève-Aéroport'],
        headway: 30,
        offset: 14,
        quays: ['3', '4'],
      ),
      DemoLine(
        'IR 90',
        _t,
        ['Brig', 'Genève-Aéroport'],
        headway: 60,
        offset: 41,
        quays: ['5', '4'],
      ),
      DemoLine(
        'L1',
        _s,
        ['Annemasse', 'Coppet'],
        headway: 15,
        offset: 6,
        quays: ['1', '2'],
      ),
      DemoLine(
        '15',
        _tram,
        ['Nations', 'Palettes'],
        headway: 6,
        offset: 2,
        quays: ['A', 'B'],
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: '8501120',
      name: 'Lausanne',
      latitude: 46.517,
      longitude: 6.629,
      modes: [_t, TransitMode.metro, _bus],
    ),
    [
      DemoLine(
        'IC 1',
        _t,
        ['St. Gallen', 'Genève-Aéroport'],
        headway: 30,
        offset: 20,
        quays: ['1', '3'],
      ),
      DemoLine(
        'IR 90',
        _t,
        ['Brig', 'Genève-Aéroport'],
        headway: 60,
        offset: 47,
        quays: ['5', '3'],
      ),
      DemoLine(
        'm2',
        TransitMode.metro,
        ['Croisettes', 'Ouchy-Olympique'],
        headway: 5,
        offset: 1,
        quays: ['1', '2'],
      ),
      DemoLine(
        '1',
        _bus,
        ['Blécherette', 'Maladière-Lac'],
        headway: 8,
        offset: 3,
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: '8506000',
      name: 'Winterthur',
      latitude: 47.500,
      longitude: 8.724,
      modes: [_t, _s, _bus],
    ),
    [
      DemoLine(
        'IC 5',
        _t,
        ['Rorschach', 'Lausanne'],
        headway: 30,
        offset: 9,
        quays: ['4', '3'],
      ),
      DemoLine(
        'S12',
        _s,
        ['Seen', 'Brugg AG'],
        headway: 30,
        offset: 15,
        quays: ['7', '8'],
      ),
      DemoLine(
        '1',
        _bus,
        ['Oberwinterthur', 'Töss'],
        headway: 7.5,
        offset: 2,
        quays: ['A', 'B'],
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: '8506302',
      name: 'St. Gallen',
      latitude: 47.423,
      longitude: 9.370,
      modes: [_t, _s, _bus],
    ),
    [
      DemoLine(
        'IC 1',
        _t,
        ['Genève-Aéroport', 'Genève-Aéroport'],
        headway: 30,
        offset: 25,
        quays: ['3'],
      ),
      DemoLine(
        'S4',
        _s,
        ['Sargans', 'Uznach'],
        headway: 30,
        offset: 8,
        quays: ['6', '7'],
      ),
      DemoLine(
        '1',
        _bus,
        ['Stephanshorn', 'Winkeln'],
        headway: 7.5,
        offset: 4,
        quays: ['A', 'B'],
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: '8505300',
      name: 'Lugano',
      latitude: 46.005,
      longitude: 8.947,
      modes: [_t, _s, TransitMode.funicular],
    ),
    [
      DemoLine(
        'IC 2',
        _t,
        ['Zürich HB', 'Chiasso'],
        headway: 60,
        offset: 28,
        quays: ['3', '2'],
      ),
      DemoLine(
        'S10',
        _s,
        ['Bellinzona', 'Como S. Giovanni'],
        headway: 30,
        offset: 12,
        quays: ['4', '5'],
      ),
      DemoLine(
        'Funicolare',
        TransitMode.funicular,
        ['Lugano Città', 'Lugano Città'],
        headway: 5,
        offset: 1,
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: '8509000',
      name: 'Chur',
      latitude: 46.853,
      longitude: 9.529,
      modes: [_t, _s, _bus],
    ),
    [
      DemoLine(
        'IC 3',
        _t,
        ['Basel SBB', 'Basel SBB'],
        headway: 60,
        offset: 16,
        quays: ['9'],
      ),
      DemoLine(
        'RE',
        _t,
        ['St. Moritz', 'Disentis/Mustér'],
        headway: 60,
        offset: 58,
        quays: ['10', '12'],
      ),
      DemoLine(
        'S12',
        _s,
        ['Schiers', 'Sargans'],
        headway: 30,
        offset: 5,
        quays: ['3', '4'],
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: 'demo:zuerich-bellevue',
      name: 'Zürich, Bellevue',
      latitude: 47.367,
      longitude: 8.545,
      modes: [_tram, _bus],
    ),
    [
      DemoLine(
        '4',
        _tram,
        ['Tiefenbrunnen', 'Werdhölzli'],
        headway: 7.5,
        offset: 3,
        quays: ['A', 'B'],
      ),
      DemoLine(
        '11',
        _tram,
        ['Rehalp', 'Auzelg'],
        headway: 7.5,
        offset: 6,
        quays: ['C', 'D'],
      ),
      DemoLine(
        '15',
        _tram,
        ['Klusplatz', 'Bucheggplatz'],
        headway: 7.5,
        offset: 1,
        quays: ['A', 'B'],
      ),
      DemoLine(
        '912',
        _bus,
        ['Universitätsspital', 'Universitätsspital'],
        headway: 15,
        offset: 9,
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: 'demo:bern-zytglogge',
      name: 'Bern, Zytglogge',
      latitude: 46.948,
      longitude: 7.448,
      modes: [_tram, _bus],
    ),
    [
      DemoLine(
        '6',
        _tram,
        ['Fischermätteli', 'Worb Dorf'],
        headway: 10,
        offset: 4,
        quays: ['A', 'B'],
      ),
      DemoLine(
        '7',
        _tram,
        ['Bümpliz', 'Ostring'],
        headway: 6,
        offset: 2,
        quays: ['A', 'B'],
      ),
      DemoLine(
        '12',
        _bus,
        ['Zentrum Paul Klee', 'Länggasse'],
        headway: 7.5,
        offset: 5,
        quays: ['C', 'D'],
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: 'demo:luzern-bahnhofquai',
      name: 'Luzern, Bahnhofquai',
      latitude: 47.051,
      longitude: 8.311,
      modes: [TransitMode.ship],
    ),
    [
      DemoLine(
        'Schiff',
        TransitMode.ship,
        ['Flüelen', 'Vitznau'],
        headway: 60,
        offset: 12,
        quays: ['1', '2'],
      ),
      DemoLine(
        'Schiff',
        TransitMode.ship,
        ['Weggis', 'Küssnacht am Rigi'],
        headway: 90,
        offset: 40,
        quays: ['3', '4'],
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: 'demo:rigi-kaltbad',
      name: 'Rigi Kaltbad-First',
      latitude: 47.053,
      longitude: 8.471,
      modes: [TransitMode.cogwheel, TransitMode.cablecar],
    ),
    [
      DemoLine(
        'Rigi Bahn',
        TransitMode.cogwheel,
        ['Rigi Kulm', 'Vitznau'],
        headway: 30,
        offset: 10,
      ),
      DemoLine(
        'Luftseilbahn',
        TransitMode.cablecar,
        ['Weggis', 'Weggis'],
        headway: 15,
        offset: 5,
      ),
    ],
  ),
  DemoStop(
    Stop(
      id: 'demo:zuerich-rigiblick',
      name: 'Zürich, Rigiblick',
      latitude: 47.389,
      longitude: 8.554,
      modes: [TransitMode.funicular, _tram],
    ),
    [
      DemoLine(
        'Seilbahn Rigiblick',
        TransitMode.funicular,
        ['Römerhof', 'Römerhof'],
        headway: 6,
        offset: 2,
      ),
      DemoLine(
        '9',
        _tram,
        ['Triemli', 'Hirzenbach'],
        headway: 7.5,
        offset: 4,
        quays: ['A', 'B'],
      ),
    ],
  ),
];
