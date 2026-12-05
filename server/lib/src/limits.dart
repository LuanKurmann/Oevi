/// Gleitendes Fenster: höchstens [limit] Ereignisse je [window].
final class SlidingWindow {
  new(this.limit, this.window);

  final int limit;
  final Duration window;
  final List<DateTime> _events = [];

  void _trim(DateTime now) =>
      _events.removeWhere((t) => now.difference(t) >= window);

  /// Gibt es noch Platz? Dann zählt das Ereignis.
  bool tryAcquire(DateTime now) {
    _trim(now);
    if (_events.length >= limit) return false;
    _events.add(now);
    return true;
  }

  /// Ereignisse im aktuellen Fenster.
  int used(DateTime now) {
    _trim(now);
    return _events.length;
  }

  /// Wann wieder Platz ist.
  Duration retryAfter(DateTime now) {
    _trim(now);
    if (_events.length < limit) return Duration.zero;
    return window - now.difference(_events.first);
  }
}

/// Tageskontingent (UTC-Tag).
final class DailyBudget {
  new(this.limit);

  final int limit;
  String? _day;
  int _used = 0;

  static String _key(DateTime now) {
    final u = now.toUtc();
    return '${u.year}-${u.month}-${u.day}';
  }

  void _roll(DateTime now) {
    final day = _key(now);
    if (day != _day) {
      _day = day;
      _used = 0;
    }
  }

  int used(DateTime now) {
    _roll(now);
    return _used;
  }

  bool tryAcquire(DateTime now) {
    _roll(now);
    if (_used >= limit) return false;
    _used++;
    return true;
  }

  /// Bis Mitternacht UTC.
  Duration retryAfter(DateTime now) {
    final u = now.toUtc();
    return DateTime.utc(u.year, u.month, u.day + 1).difference(u);
  }
}

/// Grenze je Client (IP-Adresse). Adressen liegen nur im Speicher und nur
/// so lange wie das Fenster; sie werden nie geschrieben oder geloggt.
final class ClientLimiter {
  new(this.perMinute);

  final int perMinute;
  final Map<String, SlidingWindow> _clients = {};
  DateTime? _lastSweep;

  bool tryAcquire(String client, DateTime now) {
    _sweep(now);
    return (_clients[client] ??= SlidingWindow(
      perMinute,
      const Duration(minutes: 1),
    )).tryAcquire(now);
  }

  /// Anzahl gerade bekannter Clients (für die Statistik).
  int get size => _clients.length;

  void _sweep(DateTime now) {
    final last = _lastSweep;
    if (last != null && now.difference(last) < const Duration(minutes: 1)) {
      return;
    }
    _lastSweep = now;
    _clients.removeWhere((_, w) => w.used(now) == 0);
  }
}
