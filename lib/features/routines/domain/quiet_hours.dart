import 'package:meta/meta.dart';

/// Ruhezeit: keine Benachrichtigungen, z. B. 22:00–06:00 (darf über
/// Mitternacht gehen). Standard: an, 22:00–06:00.
@immutable
final class QuietHours {
  const new({
    this.enabled = true,
    this.startMinute = 22 * 60,
    this.endMinute = 6 * 60,
  });

  /// Liest gespeicherte Werte; Unbrauchbares ergibt den Standard.
  factory fromJson(Object? json) {
    if (json is! Map<String, Object?>) return const QuietHours();
    int minute(Object? v, int fallback) =>
        v is int && v >= 0 && v < 24 * 60 ? v : fallback;
    return QuietHours(
      enabled: json['enabled'] != false,
      startMinute: minute(json['start'], 22 * 60),
      endMinute: minute(json['end'], 6 * 60),
    );
  }

  final bool enabled;
  final int startMinute;
  final int endMinute;

  /// Liegt [local] (Ortszeit) in der Ruhezeit?
  bool contains(DateTime local) {
    if (!enabled || startMinute == endMinute) return false;
    final m = local.hour * 60 + local.minute;
    return startMinute < endMinute
        ? m >= startMinute && m < endMinute
        : m >= startMinute || m < endMinute;
  }

  QuietHours copyWith({bool? enabled, int? startMinute, int? endMinute}) =>
      QuietHours(
        enabled: enabled ?? this.enabled,
        startMinute: startMinute ?? this.startMinute,
        endMinute: endMinute ?? this.endMinute,
      );

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'start': startMinute,
    'end': endMinute,
  };

  @override
  bool operator ==(Object other) =>
      other is QuietHours &&
      other.enabled == enabled &&
      other.startMinute == startMinute &&
      other.endMinute == endMinute;

  @override
  int get hashCode => Object.hash(enabled, startMinute, endMinute);
}
