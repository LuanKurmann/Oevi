import 'dart:async';
import 'dart:collection';

/// Eine zwischengespeicherte Antwort.
final class CachedResponse {
  const new({
    required this.status,
    required this.body,
    required this.contentType,
    required this.storedAt,
  });

  final int status;
  final List<int> body;
  final String contentType;
  final DateTime storedAt;
}

/// Ergebnis einer Abfrage über den Zwischenspeicher.
enum CacheOutcome { hit, miss, coalesced, stale }

/// Zwischenspeicher mit Ablaufzeit, Notreserve (veraltete Antworten) und
/// Bündelung: Kommen gleiche Anfragen gleichzeitig, geht nur eine hinaus.
final class ResponseCache {
  new({required this.maxEntries});

  final int maxEntries;
  final LinkedHashMap<String, CachedResponse> _entries = LinkedHashMap();
  final Map<String, Future<CachedResponse>> _inFlight = {};

  int get length => _entries.length;

  /// Frische Antwort (jünger als [ttl]) oder `null`.
  CachedResponse? fresh(String key, Duration ttl, DateTime now) {
    final e = _entries[key];
    if (e == null || now.difference(e.storedAt) >= ttl) return null;
    return e;
  }

  /// Veraltete, aber noch brauchbare Antwort (jünger als [ttl] + [stale]).
  CachedResponse? stale(
    String key,
    Duration ttl,
    Duration stale,
    DateTime now,
  ) {
    final e = _entries[key];
    if (e == null || now.difference(e.storedAt) >= ttl + stale) return null;
    return e;
  }

  void put(String key, CachedResponse response) {
    _entries
      ..remove(key)
      ..[key] = response;
    while (_entries.length > maxEntries) {
      _entries.remove(_entries.keys.first);
    }
  }

  /// Läuft schon eine gleiche Anfrage? Dann auf deren Ergebnis warten.
  Future<CachedResponse>? inFlight(String key) => _inFlight[key];

  /// Führt [fetch] aus und merkt sich die laufende Anfrage, bis sie fertig ist.
  Future<CachedResponse> run(
    String key,
    Future<CachedResponse> Function() fetch,
  ) {
    final future = fetch();
    _inFlight[key] = future;
    unawaited(
      future.then((_) {}, onError: (Object _) {}).whenComplete(() {
        // Block statt Pfeil: `remove` liefert die (evtl. fehlgeschlagene)
        // Anfrage zurück, die sonst erneut ausgelöst würde.
        final pending = _inFlight.remove(key);
        pending?.ignore();
      }),
    );
    return future;
  }
}
