import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/theme/oevi_colors.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/routines/domain/routine.dart';
import 'package:oevi/features/routines/domain/routine_check.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// `435` → `07:15`.
String minuteLabel(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:'
    '${(minute % 60).toString().padLeft(2, '0')}';

/// Kurzname eines Wochentags (1 = Montag) in [locale], z. B. „Mo.“.
String weekdayLabel(int weekday, String locale) =>
    // 7. Dezember 2026 ist ein Montag.
    DateFormat('E', locale).format(DateTime(2026, 12, 6 + weekday));

/// „Mo–Fr“, „Täglich“ oder „Mo., Mi.“.
String routineDaysLabel(AppLocalizations l10n, Set<int> days, String locale) {
  if (days.length == 7) return l10n.routineEveryDay;
  if (days.length == Routine.workdays.length &&
      days.containsAll(Routine.workdays)) {
    return l10n.routineWorkdays;
  }
  return [for (final d in days.toList()..sort()) weekdayLabel(d, locale)]
      .join(', ');
}

/// „Mo–Fr · 07:15–07:45“.
String routineSummary(AppLocalizations l10n, Routine r, String locale) =>
    l10n.routineSummary(
      routineDaysLabel(l10n, r.weekdays, locale),
      minuteLabel(r.startMinute),
      minuteLabel(r.endMinute),
    );

/// Filter als Text: „17 → Bern Bahnhof · 6 → Worb Dorf“ (Ziele aus der
/// Tafel, falls bekannt), sonst Linien bzw. Verkehrsmittel.
String filterSummary(
  AppLocalizations l10n,
  DepartureFilter filter,
  DepartureBoard? board, {
  String separator = ' · ',
}) {
  if (!filter.isActive) return l10n.routineAllDepartures;
  final known = {
    for (final d in directionsOf(board?.departures ?? const [])) d.key: d,
  };
  final parts = [
    for (final m in filter.modes) modeLabel(l10n, m),
    ...filter.lines.toList()..sort(compareLineNames),
    for (final key in filter.directions.toList()..sort())
      switch (known[key]) {
        LineDirection(:final line, :final destinations)
            when destinations.isNotEmpty =>
          '$line\u00a0→ ${destinations.first}',
        _ => _lineOfKey(key),
      },
  ];
  return parts.join(separator);
}

String _lineOfKey(String key) {
  final i = key.indexOf('|');
  final line = i < 0 ? key : key.substring(0, i);
  final rest = i < 0 ? '' : key.substring(i + 1);
  return rest.startsWith('>') ? '$line\u00a0→ ${rest.substring(1)}' : line;
}

/// Farbe der Ampel.
Color lightColor(BuildContext context, RoutineLight light) {
  final status = context.oeviColors.status;
  return switch (light) {
    RoutineLight.green => status.onTime,
    RoutineLight.yellow => status.delayed,
    RoutineLight.red => status.cancelled,
    RoutineLight.unknown => Theme.of(context).colorScheme.outline,
  };
}

String lightLabel(AppLocalizations l10n, RoutineLight light) => switch (light) {
  RoutineLight.green => l10n.routineLightGreen,
  RoutineLight.yellow => l10n.routineLightYellow,
  RoutineLight.red => l10n.routineLightRed,
  RoutineLight.unknown => l10n.routineLightUnknown,
};
