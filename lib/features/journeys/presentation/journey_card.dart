import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/theme/oevi_colors.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/features/journeys/presentation/journey_visuals.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Kurzansicht einer Verbindung: Zeiten, Dauer, Umstiege, Linien, Gleis.
class JourneyCard extends StatelessWidget {
  const new({required this.journey, required this.onTap, super.key});

  final Journey journey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final status = context.oeviColors.status;
    final j = journey;
    final first = j.firstRide;
    final dep = formatClock(context, j.departure);
    final arr = formatClock(context, j.arrival);
    final duration = formatJourneyDuration(l10n, j.duration);
    final transfers = l10n.journeyTransfers(j.transfers);
    final walk = j.walkBefore.inMinutes;
    final quay = first?.from.quay;
    final warnings = [
      if (j.isBroken) l10n.journeyBroken,
      if (j.disruptionIds.isNotEmpty) l10n.journeyDisrupted,
    ];
    final details = [
      if (first != null) ...[
        if (walk > 0) l10n.journeyWalk(walk),
        stopLabel(l10n, first.from),
        if (quay != null) l10n.departureQuay(quay),
      ],
    ].join(' · ');
    final semantics = [
      l10n.journeySummary(dep, arr, duration, transfers),
      for (final r in j.rides) '${modeLabel(l10n, r.mode)} ${r.line}',
      if (j.departureDelay > 0) l10n.departureDelayLong(j.departureDelay),
      details,
      ...warnings,
    ].join('. ');

    TextStyle? time(int delay) => text.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: delay > 0 ? status.delayed : null,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: OeviSpacing.md),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        label: semantics,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(OeviSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(dep, style: time(j.departureDelay)),
                    if (j.departureDelay > 0)
                      Text(
                        ' ${l10n.departureDelay(j.departureDelay)}',
                        style: text.labelLarge?.copyWith(color: status.delayed),
                      ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: OeviSpacing.sm),
                      child: Icon(Icons.arrow_forward_rounded, size: 18),
                    ),
                    Text(arr, style: time(j.arrivalDelay)),
                    const Spacer(),
                    Text(
                      '$duration\n$transfers',
                      textAlign: TextAlign.end,
                      style: text.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: OeviSpacing.sm),
                Wrap(
                  spacing: OeviSpacing.xs,
                  runSpacing: OeviSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final (i, r) in j.rides.indexed) ...[
                      if (i > 0)
                        const Icon(Icons.chevron_right_rounded, size: 18),
                      TransitPictogram(r.mode, size: 24),
                      LineBadge(line: r.line, mode: r.mode),
                    ],
                  ],
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: OeviSpacing.sm),
                  Text(details, style: text.bodyMedium),
                ],
                for (final w in warnings) ...[
                  const SizedBox(height: OeviSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: j.isBroken ? status.cancelled : status.delayed,
                      ),
                      const SizedBox(width: OeviSpacing.xs),
                      Expanded(
                        child: Text(
                          w,
                          style: text.bodyMedium?.copyWith(
                            color: j.isBroken
                                ? status.cancelled
                                : status.delayed,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
