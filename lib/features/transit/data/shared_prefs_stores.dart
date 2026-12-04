import 'dart:convert';

import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/departures/domain/departure_repository.dart';
import 'package:oevi/features/disruptions/domain/resolved_disruptions.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/stops/domain/stop_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Liest eine JSON-Liste; Unbrauchbares wird übersprungen statt die App
/// abstürzen zu lassen.
List<T> _readList<T>(
  SharedPreferences prefs,
  String key,
  T Function(Map<String, Object?>) parse,
) {
  final raw = prefs.getString(key);
  if (raw == null) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    final result = <T>[];
    for (final item in decoded) {
      try {
        result.add(parse(item as Map<String, Object?>));
      } on Object {
        // Einzelnen kaputten Eintrag auslassen.
      }
    }
    return List.unmodifiable(result);
  } on FormatException {
    return const [];
  }
}

/// Favoriten in den SharedPreferences.
class SharedPrefsFavoritesRepository implements FavoritesRepository {
  const new(this._prefs);
  final SharedPreferences _prefs;

  static const key = 'favorites.v1';

  @override
  List<Favorite> load() => _readList(_prefs, key, Favorite.fromJson);

  @override
  Future<void> save(List<Favorite> favorites) => _prefs.setString(
    key,
    jsonEncode([for (final f in favorites) f.toJson()]),
  );
}

/// Suchverlauf in den SharedPreferences.
class SharedPrefsRecentStopsRepository implements RecentStopsRepository {
  const new(this._prefs);
  final SharedPreferences _prefs;

  static const key = 'search.recent.v1';

  @override
  List<Stop> load() => _readList(_prefs, key, Stop.fromJson);

  @override
  Future<void> save(List<Stop> stops) =>
      _prefs.setString(key, jsonEncode([for (final s in stops) s.toJson()]));
}

/// Offline-Speicher der letzten Tafeln, je Haltestelle ein Eintrag. Es
/// bleiben nur die [maxBoards] zuletzt geladenen erhalten.
class SharedPrefsDepartureCache implements DepartureCache {
  new(this._prefs, {this.maxBoards = 20});
  final SharedPreferences _prefs;
  final int maxBoards;

  static const _prefix = 'departures.cache.v1.';
  static const _indexKey = 'departures.cache.v1';

  @override
  DepartureBoard? read(String stopId) {
    final raw = _prefs.getString('$_prefix$stopId');
    if (raw == null) return null;
    try {
      return DepartureBoard.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(DepartureBoard board) async {
    final index = [
      board.stopId,
      ...?_prefs.getStringList(_indexKey)?.where((id) => id != board.stopId),
    ];
    for (final old in index.skip(maxBoards)) {
      await _prefs.remove('$_prefix$old');
    }
    await _prefs.setStringList(_indexKey, index.take(maxBoards).toList());
    await _prefs.setString(
      '$_prefix${board.stopId}',
      jsonEncode(board.toJson()),
    );
  }
}

/// Gesehene und behobene Störungen in den SharedPreferences.
class SharedPrefsDisruptionMemoryStore implements DisruptionMemoryStore {
  new(this._prefs);

  static const key = 'disruptions.memory.v1';

  final SharedPreferences _prefs;

  @override
  DisruptionMemory load() {
    final raw = _prefs.getString(key);
    if (raw == null) return (seen: const [], resolved: const []);
    try {
      final json = jsonDecode(raw) as Map<String, Object?>;
      List<ResolvedDisruption> list(Object? v) => [
        if (v is List)
          for (final e in v)
            if (e is Map<String, Object?>) ResolvedDisruption.fromJson(e),
      ];
      return (seen: list(json['seen']), resolved: list(json['resolved']));
    } on Object {
      // Kaputter Eintrag: von vorne beginnen statt abstürzen.
      return (seen: const [], resolved: const []);
    }
  }

  @override
  Future<void> save(DisruptionMemory memory) => _prefs.setString(
    key,
    jsonEncode({
      'seen': [for (final s in memory.seen) s.toJson()],
      'resolved': [for (final r in memory.resolved) r.toJson()],
    }),
  );
}
