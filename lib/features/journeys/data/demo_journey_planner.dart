import 'dart:math' as math;

import 'package:oevi/core/result.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/features/nearby/domain/nearby_stop.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/data/demo_disruptions.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';

/// Erfundene, aber plausible Verbindungen zwischen den Demo-Haltestellen:
/// in der Stadt direkt, sonst mit Zubringer zum Bahnhof, Zug und
/// Anschluss. Deterministisch, alle 30 Minuten.
class DemoJourneyPlanner implements JourneyPlanner {
  new({
    required this._clock,
    this.latency = const Duration(milliseconds: 350),
    this.language = 'de',
  });

  final DateTime Function() _clock;
  final Duration latency;
  final String language;

  static const int count = 4;
  static const Duration _transfer = Duration(minutes: 5);

  @override
  Future<Result<JourneyResults>> plan({
    required ResolvedPlace from,
    required ResolvedPlace to,
    required JourneyTime time,
  }) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final a = _demoStop(from);
    final b = _demoStop(to);
    if (a == null || b == null) {
      return const Result.ok((journeys: [], disruptions: []));
    }
    final now = _clock();
    final journeys = <Journey>[];
    final template = _template(a, b, from, to);
    final total = template.fold(Duration.zero, (s, l) => s + l.$3);
    // Abfahrten zur halben Stunde (+ Versatz je Start).
    final offset = Duration(minutes: _hash(a.stop.id) % 30);
    final anchor = time.at ?? now;
    final local = anchor.toLocal();
    var start = DateTime(local.year, local.month, local.day).add(offset);
    final target = time.arriveBy ? anchor.subtract(total) : anchor;
    while (start.isBefore(target)) {
      start = start.add(const Duration(minutes: 30));
    }
    if (time.arriveBy) {
      start = start.subtract(const Duration(minutes: 30 * count));
    }
    for (var i = 0; i < count; i++) {
      final t0 = start.add(Duration(minutes: 30 * i)).toUtc();
      journeys.add(_build('demo-$i', template, t0, delay: i == 1 ? 2 : 0));
    }
    final disruptions = <Disruption>[
      for (final id in {a.stop.id, b.stop.id})
        ...demoDisruptions(id, now, language),
    ];
    final ids = {for (final d in disruptions) d.id};
    return Result.ok((
      journeys: [
        for (final j in journeys)
          if (ids.isEmpty) j else _withDisruptions(j, ids.toList()),
      ],
      disruptions: disruptions,
    ));
  }

  /// Teilstücke: (Art, Von, Dauer, Linie, Ziel, Nach).
  List<_LegPlan> _template(
    DemoStop a,
    DemoStop b,
    ResolvedPlace from,
    ResolvedPlace to,
  ) {
    final plan = <_LegPlan>[];
    if (from.stop == null) plan.add(_walk(from.name, a.stop.name, 6));
    final km = _km(a.stop, b.stop);
    if (km < 8) {
      final line = a.lines.first;
      plan.add(
        _ride(a.stop.name, b.stop.name, math.max(4, (km * 2.5).round()), line),
      );
    } else {
      final hubA = _hub(a);
      final hubB = _hub(b);
      if (hubA != a) {
        plan
          ..add(_ride(a.stop.name, hubA.stop.name, 8, a.lines.first))
          ..add(_walk(hubA.stop.name, hubA.stop.name, 5));
      }
      final train = hubA.lines.firstWhere(
        (l) => l.mode == TransitMode.train,
        orElse: () => hubA.lines.first,
      );
      plan.add(
        _ride(
          hubA.stop.name,
          hubB.stop.name,
          math.max(15, (_km(hubA.stop, hubB.stop) / 1.4).round()),
          train,
          destination: hubB.stop.name,
        ),
      );
      if (hubB != b) {
        plan
          ..add(_walk(hubB.stop.name, hubB.stop.name, 4))
          ..add(_ride(hubB.stop.name, b.stop.name, 7, hubB.lines.last));
      }
    }
    if (to.stop == null) plan.add(_walk(b.stop.name, to.name, 6));
    return plan;
  }

  Journey _build(String id, List<_LegPlan> plan, DateTime t0, {int delay = 0}) {
    final legs = <JourneyLeg>[];
    var t = t0;
    var firstRide = true;
    for (final p in plan) {
      final end = t.add(p.$3);
      final (kind, fromName, _, line, destination, toName) = p;
      if (kind == null) {
        legs.add(
          WalkLeg(
            from: JourneyStop(name: fromName),
            to: JourneyStop(name: toName),
            duration: p.$3,
          ),
        );
      } else {
        final late = firstRide ? delay : 0;
        legs.add(
          RideLeg(
            from: JourneyStop(
              name: fromName,
              stopId: _idOf(fromName),
              plannedTime: t,
              estimatedTime: t.add(Duration(minutes: late)),
              plannedQuay: kind.quays.firstOrNull,
            ),
            to: JourneyStop(
              name: toName,
              stopId: _idOf(toName),
              plannedTime: end,
              estimatedTime: end.add(Duration(minutes: late)),
              plannedQuay: kind.quays.lastOrNull,
            ),
            line: kind.name,
            mode: kind.mode,
            destination: destination,
            direction: 'H',
          ),
        );
        firstRide = false;
      }
      t = end.add(kind == null ? Duration.zero : _transferGap(plan, p));
    }
    final rides = legs.whereType<RideLeg>().toList();
    final walkBefore = _walkBefore(legs);
    final walkAfter = _walkAfter(legs);
    final dep = rides.first.from;
    final arr = rides.last.to;
    return Journey(
      id: id,
      legs: legs,
      departure: dep.time!.subtract(walkBefore),
      arrival: arr.time!.add(walkAfter),
      plannedDeparture: dep.plannedTime!.subtract(walkBefore),
      plannedArrival: arr.plannedTime!.add(walkAfter),
    );
  }

  Duration _transferGap(List<_LegPlan> plan, _LegPlan p) {
    final i = plan.indexOf(p);
    // Nach einer Fahrt mit folgendem Fussweg: der Fussweg zählt selbst.
    return i + 1 < plan.length && plan[i + 1].$1 == null
        ? Duration.zero
        : _transfer;
  }

  static Duration _walkBefore(List<JourneyLeg> legs) => legs
      .takeWhile((l) => l is WalkLeg)
      .fold(Duration.zero, (s, l) => s + l.duration);

  static Duration _walkAfter(List<JourneyLeg> legs) => legs.reversed
      .takeWhile((l) => l is WalkLeg)
      .fold(Duration.zero, (s, l) => s + l.duration);

  Journey _withDisruptions(Journey j, List<String> ids) => Journey(
    id: j.id,
    legs: [
      for (final (i, l) in j.legs.indexed)
        if (l is RideLeg && i == j.legs.indexOf(j.rides.last))
          RideLeg(
            from: l.from,
            to: l.to,
            line: l.line,
            mode: l.mode,
            destination: l.destination,
            direction: l.direction,
            disruptionIds: ids,
          )
        else
          l,
    ],
    departure: j.departure,
    arrival: j.arrival,
    plannedDeparture: j.plannedDeparture,
    plannedArrival: j.plannedArrival,
  );

  /// Demo-Haltestelle zu Start bzw. Ziel; ein Standort nimmt die nächste.
  static DemoStop? _demoStop(ResolvedPlace p) {
    if (p.stop case final stop?) {
      return _all.where((s) => s.stop.id == stop.id).firstOrNull;
    }
    final pos = p.position;
    if (pos == null) return null;
    final nearest = rankNearby(pos, [for (final s in _all) s.stop]).first;
    return _all.firstWhere((s) => s.stop.id == nearest.stop.id);
  }

  static String? _idOf(String name) =>
      _all.where((s) => s.stop.name == name).firstOrNull?.stop.id;

  static List<DemoStop> get _all => [
    for (final s in DemoTransitGateway.stops) DemoStop.byId(s.id),
  ];

  /// Nächster Bahnhof mit Fernverkehr.
  static DemoStop _hub(DemoStop s) {
    final trains = [
      for (final d in _all)
        if (d.lines.any((l) => l.mode == TransitMode.train)) d,
    ];
    if (trains.contains(s)) return s;
    trains.sort((x, y) => _km(s.stop, x.stop).compareTo(_km(s.stop, y.stop)));
    return trains.first;
  }

  static double _km(Stop a, Stop b) =>
      GeoPoint(
        a.latitude ?? 0,
        a.longitude ?? 0,
      ).distanceTo(GeoPoint(b.latitude ?? 0, b.longitude ?? 0)) /
      1000;

  static _LegPlan _walk(String from, String to, int minutes) =>
      (null, from, Duration(minutes: minutes), null, '', to);

  static _LegPlan _ride(
    String from,
    String to,
    int minutes,
    DemoLine line, {
    String? destination,
  }) => (
    line,
    from,
    Duration(minutes: minutes),
    line.name,
    destination ?? line.destinations.first,
    to,
  );

  static int _hash(String s) {
    var h = 0x811c9dc5;
    for (final c in s.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0x7fffffff;
    }
    return h;
  }
}

/// (Linie oder `null` für Fussweg, Von, Dauer, Linienname, Ziel, Nach).
typedef _LegPlan = (DemoLine?, String, Duration, String?, String, String);
