import 'package:material_ui/material_ui.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/journeys/application/journey_providers.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Dauer, z. B. „48 Min.“ oder „1 Std. 8 Min.“.
String formatJourneyDuration(AppLocalizations l10n, Duration d) {
  final minutes = d.inMinutes < 0 ? 0 : d.inMinutes;
  return minutes < 60
      ? l10n.journeyMinutes(minutes)
      : l10n.journeyHoursMinutes(minutes ~/ 60, minutes % 60);
}

/// Anzeigename eines Ortes.
String placeLabel(AppLocalizations l10n, JourneyPlace place) => switch (place) {
  JourneyStopPlace(:final stop) => stop.name,
  HerePlace() => l10n.journeyHere,
};

/// Name eines Halts; der Standort heisst „Mein Standort“.
String stopLabel(AppLocalizations l10n, JourneyStop stop) =>
    stop.name == journeyHereName ? l10n.journeyHere : stop.name;

/// „Jetzt“, „Ab 18:30“, „An morgen 07:15“.
String journeyTimeLabel(BuildContext context, JourneyTime time, DateTime now) {
  final l10n = AppLocalizations.of(context);
  final at = time.at;
  if (at == null) return l10n.journeyNow;
  final local = at.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final clock = formatClock(context, at);
  final diff = day.difference(today).inDays;
  final text = switch (diff) {
    0 => clock,
    1 => '${l10n.journeyTomorrow} $clock',
    _ =>
      '${MaterialLocalizations.of(context).formatShortMonthDay(local)} $clock',
  };
  return time.arriveBy
      ? l10n.journeyArriveAt(text)
      : l10n.journeyDepartAt(text);
}
