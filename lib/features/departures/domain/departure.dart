import 'package:meta/meta.dart';
import 'package:oevi/features/departures/domain/quay.dart';
import 'package:oevi/features/stops/domain/stop.dart';

/// Eine Abfahrt an einer Haltestelle.
@immutable
final class Departure {
  const new({
    required this.id,
    required this.line,
    required this.mode,
    required this.destination,
    required this.plannedTime,
    this.estimatedTime,
    this.plannedQuay,
    this.estimatedQuay,
    this.cancelled = false,
    this.hasDisruption = false,
  });

  /// Liest eine gespeicherte Abfahrt. Wirft [FormatException] bei
  /// unbrauchbaren Daten.
  factory fromJson(Map<String, Object?> json) {
    final planned = DateTime.tryParse(json['planned'] as String? ?? '');
    final id = json['id'];
    final line = json['line'];
    final destination = json['to'];
    if (planned == null ||
        id is! String ||
        line is! String ||
        destination is! String) {
      throw const FormatException('Abfahrt unvollständig');
    }
    final estimated = json['estimated'] as String?;
    return Departure(
      id: id,
      line: line,
      mode: TransitMode.fromName(json['mode'] as String?),
      destination: destination,
      plannedTime: planned,
      estimatedTime: estimated == null ? null : DateTime.tryParse(estimated),
      plannedQuay: json['quay'] as String?,
      estimatedQuay: json['newQuay'] as String?,
      cancelled: json['cancelled'] == true,
      hasDisruption: json['disruption'] == true,
    );
  }

  /// Eindeutige Kennung der Fahrt.
  final String id;

  /// Anzeigename der Linie (z. B. `IC 1`, `S3`, `9`).
  final String line;

  final TransitMode mode;

  /// Ziel der Fahrt.
  final String destination;

  /// Geplante Abfahrt (UTC).
  final DateTime plannedTime;

  /// Prognose (UTC), falls Echtzeitdaten vorliegen.
  final DateTime? estimatedTime;

  final String? plannedQuay;
  final String? estimatedQuay;

  /// Fällt aus bzw. hält hier nicht.
  final bool cancelled;

  /// Zu dieser Fahrt gibt es eine Störungsmeldung.
  final bool hasDisruption;

  /// Massgebliche Zeit: Prognose, sonst Fahrplan.
  DateTime get effectiveTime => estimatedTime ?? plannedTime;

  /// Verspätung in ganzen Minuten (abgerundet), `0` ohne Echtzeit oder
  /// bei verfrühter Abfahrt.
  int get delayMinutes {
    final estimated = estimatedTime;
    if (estimated == null) return 0;
    final minutes = estimated.difference(plannedTime).inMinutes;
    return minutes < 0 ? 0 : minutes;
  }

  bool get hasRealtime => estimatedTime != null;

  /// Massgebliches Gleis bzw. Kante.
  String? get quay => estimatedQuay ?? plannedQuay;

  /// Gleis bzw. Kante hat sich geändert (Präzisierungen wie `41/42` → `42`
  /// zählen nicht, siehe [isQuayChange]).
  bool get quayChanged =>
      estimatedQuay != null &&
      plannedQuay != null &&
      isQuayChange(plannedQuay!, estimatedQuay!);

  /// Ist die Abfahrt (mit [grace] Toleranz) schon vorbei?
  bool hasLeft(DateTime now, {Duration grace = const Duration(seconds: 30)}) =>
      effectiveTime.isBefore(now.subtract(grace));

  Map<String, Object?> toJson() => {
    'id': id,
    'line': line,
    'mode': mode.name,
    'to': destination,
    'planned': plannedTime.toUtc().toIso8601String(),
    if (estimatedTime != null)
      'estimated': estimatedTime!.toUtc().toIso8601String(),
    if (plannedQuay != null) 'quay': plannedQuay,
    if (estimatedQuay != null) 'newQuay': estimatedQuay,
    if (cancelled) 'cancelled': true,
    if (hasDisruption) 'disruption': true,
  };

  @override
  bool operator ==(Object other) =>
      other is Departure &&
      other.id == id &&
      other.line == line &&
      other.mode == mode &&
      other.destination == destination &&
      other.plannedTime == plannedTime &&
      other.estimatedTime == estimatedTime &&
      other.plannedQuay == plannedQuay &&
      other.estimatedQuay == estimatedQuay &&
      other.cancelled == cancelled &&
      other.hasDisruption == hasDisruption;

  @override
  int get hashCode => Object.hash(
    id,
    line,
    mode,
    destination,
    plannedTime,
    estimatedTime,
    plannedQuay,
    estimatedQuay,
    cancelled,
    hasDisruption,
  );

  @override
  String toString() => 'Departure($line → $destination, $plannedTime)';
}
