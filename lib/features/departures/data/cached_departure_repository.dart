import 'dart:async';

import 'package:oevi/core/result.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/departures/domain/departure_repository.dart';

/// Lädt Abfahrten schonend:
///
/// - frische Tafeln (jünger als [maxAge]) kommen aus dem Arbeitsspeicher,
/// - gleichzeitige Anfragen für dieselbe Haltestelle teilen sich eine
///   Abfrage,
/// - jede erfolgreiche Tafel landet im Offline-Speicher,
/// - schlägt die Abfrage fehl, kommt der letzte bekannte Stand (als
///   veraltet markiert, ohne bereits abgefahrene Kurse).
class CachedDepartureRepository {
  new({
    required this._source,
    required this._cache,
    required this._clock,
    this.maxAge = const Duration(seconds: 30),
  });

  final DepartureSource _source;
  final DepartureCache _cache;
  final DateTime Function() _clock;
  final Duration maxAge;

  final Map<String, DepartureBoard> _memory = {};
  final Map<String, Future<Result<DepartureBoard>>> _inFlight = {};

  /// Tafel für [stopId]. Mit [force] wird die Frische-Grenze ignoriert
  /// (z. B. beim Herunterziehen zum Aktualisieren).
  Future<Result<DepartureBoard>> load(String stopId, {bool force = false}) {
    final now = _clock();
    final fresh = _memory[stopId];
    if (!force && fresh != null && now.difference(fresh.fetchedAt) < maxAge) {
      return Future.syncValue(Result.ok(fresh.upcoming(now)));
    }
    return _inFlight[stopId] ??= _fetch(stopId).whenComplete(() {
      // Bewusst kein `=>`: Sonst würde `whenComplete` auf die entfernte
      // Future warten – also auf sich selbst.
      unawaited(_inFlight.remove(stopId));
    });
  }

  /// Letzter bekannter Stand ohne Abfrage (für den ersten Bildaufbau).
  DepartureBoard? peek(String stopId) {
    final board = _memory[stopId] ?? _cache.read(stopId);
    return board?.upcoming(_clock());
  }

  Future<Result<DepartureBoard>> _fetch(String stopId) async {
    final result = await _source.departures(stopId);
    final now = _clock();
    switch (result) {
      case Ok(:final value):
        final board = DepartureBoard(
          stopId: stopId,
          departures: value.departures,
          disruptions: value.disruptions,
          fetchedAt: now.toUtc(),
        );
        _memory[stopId] = board;
        await _cache.write(board);
        return Result.ok(board.upcoming(now));
      case Err(:final failure):
        final cached = _memory[stopId] ?? _cache.read(stopId);
        if (cached == null) return Result.err(failure);
        return Result.ok(cached.upcoming(now).asStale(failure));
    }
  }
}
