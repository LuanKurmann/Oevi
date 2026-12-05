import 'package:meta/meta.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/stops/domain/stop.dart';

/// Wie weit vor Beginn des Zeitfensters Övi schon schaut (Konzept §5.7).
const Duration routineLeadTime = Duration(minutes: 30);

/// Wo eine Routine gerade steht.
enum RoutinePhase {
  /// Heute nicht (falscher Wochentag, pausiert) oder noch lange nicht.
  idle,

  /// Bis 30 Minuten vor Beginn: Övi schaut schon.
  soon,

  /// Im Zeitfenster.
  active,

  /// Für heute vorbei.
  done,
}

/// Eine Pendel-Routine: Haltestelle (+ Linien-/Richtungsfilter),
/// Wochentage und Zeitfenster, z. B. „Mo–Fr, 07:15–07:45, Fischermätteli,
/// 17 Richtung Bern“. Nur lokal gespeichert.
@immutable
final class Routine {
  const new({
    required this.id,
    required this.stop,
    required this.startMinute,
    required this.endMinute,
    this.name,
    this.emoji,
    this.filter = DepartureFilter.none,
    this.weekdays = workdays,
    this.delayThreshold = 3,
    this.notify = true,
    this.pausedOn,
  }) : assert(startMinute < endMinute, 'Zeitfenster endet vor dem Beginn');

  /// Liest eine gespeicherte Routine. Wirft [FormatException].
  factory fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final stop = json['stop'];
    final start = json['start'];
    final end = json['end'];
    if (id is! String ||
        stop is! Map<String, Object?> ||
        start is! int ||
        end is! int ||
        start < 0 ||
        end > minutesPerDay ||
        start >= end) {
      throw const FormatException('Routine unvollständig');
    }
    final filter = json['filter'];
    final days = json['days'];
    return Routine(
      id: id,
      stop: Stop.fromJson(stop),
      startMinute: start,
      endMinute: end,
      name: json['name'] as String?,
      emoji: json['emoji'] as String?,
      filter: filter is Map<String, Object?>
          ? DepartureFilter.fromJson(filter)
          : DepartureFilter.none,
      weekdays: days is List
          ? {
              for (final d in days)
                if (d is int && d >= DateTime.monday && d <= DateTime.sunday) d,
            }
          : workdays,
      delayThreshold: (json['delay'] as int? ?? 3).clamp(1, 30),
      notify: json['notify'] != false,
      pausedOn: json['pausedOn'] as String?,
    );
  }

  static const int minutesPerDay = 24 * 60;

  /// Montag bis Freitag.
  static const Set<int> workdays = {
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
  };

  final String id;
  final Stop stop;

  /// Beginn des Zeitfensters in Minuten nach Mitternacht (Ortszeit).
  final int startMinute;

  /// Ende des Zeitfensters in Minuten nach Mitternacht (Ortszeit).
  final int endMinute;

  /// Eigener Name („Zur Arbeit“), sonst der Haltestellenname.
  final String? name;
  final String? emoji;

  /// Nur diese Abfahrten (Verkehrsmittel, Linien, Richtungen).
  final DepartureFilter filter;

  /// Wochentage nach [DateTime.weekday] (1 = Montag).
  final Set<int> weekdays;

  /// Ab so vielen Minuten Verspätung meldet sich Övi.
  final int delayThreshold;

  /// Benachrichtigungen für diese Routine.
  final bool notify;

  /// Für diesen Tag pausiert („heute Homeoffice“), als `yyyy-mm-dd`.
  final String? pausedOn;

  /// Anzeigename.
  String get title {
    final n = name?.trim();
    return n == null || n.isEmpty ? stop.name : n;
  }

  /// Läuft die Routine am Tag von [local] (Wochentag, nicht pausiert)?
  bool runsOn(DateTime local) =>
      weekdays.contains(local.weekday) && !isPausedOn(local);

  bool isPausedOn(DateTime local) => pausedOn == dayKey(local);

  /// Beginn und Ende des Zeitfensters am Tag von [local].
  ({DateTime start, DateTime end}) windowOn(DateTime local) {
    final day = DateTime(local.year, local.month, local.day);
    return (
      start: day.add(Duration(minutes: startMinute)),
      end: day.add(Duration(minutes: endMinute)),
    );
  }

  /// Phase zum Zeitpunkt [local] (Ortszeit).
  RoutinePhase phaseAt(DateTime local) {
    if (!runsOn(local)) return RoutinePhase.idle;
    final w = windowOn(local);
    if (local.isBefore(w.start.subtract(routineLeadTime))) {
      return RoutinePhase.idle;
    }
    if (local.isBefore(w.start)) return RoutinePhase.soon;
    if (local.isBefore(w.end)) return RoutinePhase.active;
    return RoutinePhase.done;
  }

  /// Schaut Övi gerade hin (kurz vor oder im Zeitfenster)?
  bool isWatchedAt(DateTime local) {
    final phase = phaseAt(local);
    return phase == RoutinePhase.soon || phase == RoutinePhase.active;
  }

  /// Nächster Zeitpunkt ab [local], an dem Övi zu schauen beginnt (30 min
  /// vor dem Fenster), über Pausen und freie Tage hinweg. `null` ohne
  /// Wochentage. Läuft das Fenster gerade, ist es [local] selbst.
  DateTime? nextWatchStart(DateTime local) {
    if (weekdays.isEmpty) return null;
    if (isWatchedAt(local)) return local;
    for (var i = 0; i <= 7; i++) {
      final day = DateTime(local.year, local.month, local.day + i);
      if (!runsOn(day)) continue;
      final begin = windowOn(day).start.subtract(routineLeadTime);
      if (begin.isAfter(local)) return begin;
    }
    return null;
  }

  Routine copyWith({
    Stop? stop,
    int? startMinute,
    int? endMinute,
    String? name,
    String? emoji,
    DepartureFilter? filter,
    Set<int>? weekdays,
    int? delayThreshold,
    bool? notify,
    String? pausedOn,
    bool clearName = false,
    bool clearEmoji = false,
    bool clearPause = false,
  }) => Routine(
    id: id,
    stop: stop ?? this.stop,
    startMinute: startMinute ?? this.startMinute,
    endMinute: endMinute ?? this.endMinute,
    name: clearName ? null : name ?? this.name,
    emoji: clearEmoji ? null : emoji ?? this.emoji,
    filter: filter ?? this.filter,
    weekdays: weekdays ?? this.weekdays,
    delayThreshold: delayThreshold ?? this.delayThreshold,
    notify: notify ?? this.notify,
    pausedOn: clearPause ? null : pausedOn ?? this.pausedOn,
  );

  /// Für heute pausieren bzw. wieder aufnehmen.
  Routine pausedFor(DateTime local, {required bool paused}) =>
      paused ? copyWith(pausedOn: dayKey(local)) : copyWith(clearPause: true);

  Map<String, Object?> toJson() => {
    'id': id,
    'stop': stop.toJson(),
    'start': startMinute,
    'end': endMinute,
    if (name != null) 'name': name,
    if (emoji != null) 'emoji': emoji,
    if (filter.isActive) 'filter': filter.toJson(),
    'days': weekdays.toList()..sort(),
    'delay': delayThreshold,
    if (!notify) 'notify': false,
    if (pausedOn != null) 'pausedOn': pausedOn,
  };

  @override
  bool operator ==(Object other) =>
      other is Routine &&
      other.id == id &&
      other.stop == stop &&
      other.startMinute == startMinute &&
      other.endMinute == endMinute &&
      other.name == name &&
      other.emoji == emoji &&
      other.filter == filter &&
      other.weekdays.length == weekdays.length &&
      other.weekdays.containsAll(weekdays) &&
      other.delayThreshold == delayThreshold &&
      other.notify == notify &&
      other.pausedOn == pausedOn;

  @override
  int get hashCode => Object.hash(
    id,
    stop,
    startMinute,
    endMinute,
    name,
    emoji,
    filter,
    Object.hashAllUnordered(weekdays),
    delayThreshold,
    notify,
    pausedOn,
  );

  @override
  String toString() => 'Routine($id, $title, $startMinute–$endMinute)';
}

/// Tag als `yyyy-mm-dd` (Ortszeit).
String dayKey(DateTime local) =>
    '${local.year.toString().padLeft(4, '0')}-'
    '${local.month.toString().padLeft(2, '0')}-'
    '${local.day.toString().padLeft(2, '0')}';

/// Speicher für Routinen (nur lokal auf dem Gerät).
abstract interface class RoutinesRepository {
  List<Routine> load();
  Future<void> save(List<Routine> routines);
}
