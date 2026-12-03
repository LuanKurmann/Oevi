import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Name einer Ursache.
String causeLabel(AppLocalizations l10n, DisruptionCause cause) =>
    switch (cause) {
      DisruptionCause.construction => l10n.disruptionCauseConstruction,
      DisruptionCause.weather => l10n.disruptionCauseWeather,
      DisruptionCause.technical => l10n.disruptionCauseTechnical,
      DisruptionCause.accident => l10n.disruptionCauseAccident,
      DisruptionCause.event => l10n.disruptionCauseEvent,
      DisruptionCause.other => l10n.disruptionCauseOther,
    };

/// Illustration einer Ursache.
String causeIllustration(DisruptionCause cause) =>
    OeviAssets.disruption(cause.name);

/// Symbol einer Ursache (klein, z. B. in Chips).
IconData causeIcon(DisruptionCause cause) => switch (cause) {
  DisruptionCause.construction => Icons.construction_rounded,
  DisruptionCause.weather => Icons.thunderstorm_rounded,
  DisruptionCause.technical => Icons.build_rounded,
  DisruptionCause.accident => Icons.report_rounded,
  DisruptionCause.event => Icons.celebration_rounded,
  DisruptionCause.other => Icons.info_rounded,
};

/// Zeitpunkt kurz: „heute 20:00“, „morgen 05:00“, sonst „Sa 5.12., 00:30“.
String formatWhen(BuildContext context, DateTime time, DateTime now) {
  final l10n = AppLocalizations.of(context);
  final local = time.toLocal();
  final today = DateUtils.dateOnly(now.toLocal());
  final day = DateUtils.dateOnly(local);
  final clock = formatClock(context, local);
  if (day == today) return l10n.disruptionToday(clock);
  if (day == today.add(const Duration(days: 1))) {
    return l10n.disruptionTomorrow(clock);
  }
  final locale = Localizations.localeOf(context).toLanguageTag();
  return '${DateFormat('E d.M.', locale).format(local)}, $clock';
}

/// Status: „Gilt jetzt · bis heute 20:00“ oder „Geplant ab Sa 5.12., 00:30“.
String disruptionStatus(BuildContext context, Disruption d, DateTime now) {
  final l10n = AppLocalizations.of(context);
  final utc = now.toUtc();
  if (d.isActiveAt(utc)) {
    final end = d.endAfter(utc);
    return end == null
        ? l10n.disruptionActive
        : l10n.disruptionActiveUntil(formatWhen(context, end, now));
  }
  final start = d.nextStartAfter(utc);
  return start == null
      ? l10n.disruptionActive
      : l10n.disruptionPlannedFrom(formatWhen(context, start, now));
}
