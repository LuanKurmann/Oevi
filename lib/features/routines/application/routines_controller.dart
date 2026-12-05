import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/routines/domain/quiet_hours.dart';
import 'package:oevi/features/routines/domain/routine.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';

final routinesRepositoryProvider = Provider<RoutinesRepository>(
  (ref) => SharedPrefsRoutinesRepository(ref.watch(sharedPreferencesProvider)),
);

/// Gesendete Routinen-Meldungen (gegen doppelte Benachrichtigungen).
final sentAlertsProvider = Provider<SharedPrefsSentAlerts>(
  (ref) => SharedPrefsSentAlerts(ref.watch(sharedPreferencesProvider)),
);

/// Alle Routinen in der gespeicherten Reihenfolge.
final routinesProvider = NotifierProvider<RoutinesController, List<Routine>>(
  RoutinesController.new,
);

class RoutinesController extends Notifier<List<Routine>> {
  @override
  List<Routine> build() => ref.watch(routinesRepositoryProvider).load();

  /// Neue, eindeutige Kennung.
  String newId() {
    final now = ref.read(clockProvider)();
    final base = 'r${now.microsecondsSinceEpoch.toRadixString(36)}';
    var n = 0;
    String id() => n == 0 ? base : '$base-$n';
    while (state.any((r) => r.id == id())) {
      n++;
    }
    return id();
  }

  /// Fügt hinzu oder ersetzt (gleiche Kennung).
  Future<void> save(Routine routine) => _set(
    state.any((r) => r.id == routine.id)
        ? [
            for (final r in state)
              if (r.id == routine.id) routine else r,
          ]
        : [...state, routine],
  );

  /// Entfernt die Routine und liefert sie samt Position (für „Rückgängig“).
  Future<(Routine, int)?> remove(String id) async {
    final index = state.indexWhere((r) => r.id == id);
    if (index < 0) return null;
    final removed = state[index];
    await _set([...state]..removeAt(index));
    return (removed, index);
  }

  /// Setzt eine entfernte Routine wieder ein.
  Future<void> restore(Routine routine, int index) {
    if (state.any((r) => r.id == routine.id)) return Future.value();
    return _set(List.of(state)..insert(index.clamp(0, state.length), routine));
  }

  /// „Heute Homeoffice“: nur für heute aus- bzw. wieder einschalten.
  Future<void> pauseToday(String id, {required bool paused}) {
    final now = ref.read(clockProvider)();
    return _set([
      for (final r in state)
        if (r.id == id) r.pausedFor(now, paused: paused) else r,
    ]);
  }

  Future<void> _set(List<Routine> next) async {
    state = List.unmodifiable(next);
    await ref.read(routinesRepositoryProvider).save(state);
  }
}

/// Routinen, auf die Övi gerade schaut (kurz vor oder im Zeitfenster),
/// laufende zuerst. [now] ist Ortszeit. Mit [includePaused] auch die für
/// heute pausierten (damit „Heute“ sie wieder aufnehmen kann).
List<Routine> watchedRoutines(
  List<Routine> routines,
  DateTime now, {
  bool includePaused = false,
}) {
  Routine probe(Routine r) => includePaused ? r.copyWith(clearPause: true) : r;
  final watched = [
    for (final r in routines)
      if (probe(r).isWatchedAt(now)) r,
  ];
  int rank(Routine r) => probe(r).phaseAt(now) == RoutinePhase.active ? 0 : 1;
  return watched..sort((a, b) {
    final byPhase = rank(a).compareTo(rank(b));
    return byPhase != 0 ? byPhase : a.startMinute.compareTo(b.startMinute);
  });
}

/// Ruhezeit für Benachrichtigungen (gilt für alle Routinen).
final quietHoursProvider = NotifierProvider<QuietHoursController, QuietHours>(
  QuietHoursController.new,
);

class QuietHoursController extends Notifier<QuietHours> {
  static const key = 'routines.quiet.v1';

  @override
  QuietHours build() {
    final raw = ref.read(sharedPreferencesProvider).getString(key);
    if (raw == null) return const QuietHours();
    try {
      return QuietHours.fromJson(jsonDecode(raw));
    } on FormatException {
      return const QuietHours();
    }
  }

  Future<void> set(QuietHours quiet) async {
    state = quiet;
    await ref
        .read(sharedPreferencesProvider)
        .setString(key, jsonEncode(quiet.toJson()));
  }
}
