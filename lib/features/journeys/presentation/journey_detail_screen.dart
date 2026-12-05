import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/design_system/theme/oevi_colors.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/disruptions/presentation/disruption_card.dart';
import 'package:oevi/features/disruptions/presentation/disruption_sheet.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/features/journeys/presentation/journey_visuals.dart';
import 'package:oevi/features/routines/presentation/routine_editor.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Alle Teilstücke einer Verbindung mit Gleisen, Verspätungen, Fusswegen
/// und Störungen.
class JourneyDetailScreen extends ConsumerWidget {
  const new({
    required this.journey,
    required this.destination,
    this.disruptions = const [],
    super.key,
  });

  final Journey journey;

  /// Anzeigename des Ziels (für den Namen einer Routine).
  final String destination;
  final List<Disruption> disruptions;

  Future<void> _saveRoutine(BuildContext context, WidgetRef ref) async {
    final ride = journey.firstRide!;
    final l10n = AppLocalizations.of(context);
    final local = journey.firstRide!.from.plannedTime!.toLocal();
    final minute = local.hour * 60 + local.minute;
    // Fenster um die Abfahrt: 10 Minuten davor bis 20 Minuten danach.
    final start = math.max(0, (minute - 10) ~/ 5 * 5);
    final end = math.min(24 * 60, start + 30);
    final stop = Stop(
      id: ride.from.stopId!,
      name: ride.from.name,
      modes: [ride.mode],
    );
    final draft =
        newRoutineDraft(
          ref,
          Favorite(stop: stop),
          filter: DepartureFilter(directions: {ride.directionKey}),
        ).copyWith(
          startMinute: start,
          endMinute: end,
          name: l10n.journeyRoutineName(destination),
        );
    await showRoutineEditor(context, draft, isNew: true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final now = ref.read(clockProvider)();
    final j = journey;
    final relevant = [
      for (final d in disruptions)
        if (j.disruptionIds.contains(d.id)) d,
    ];
    final canSave =
        j.firstRide?.from.stopId != null &&
        j.firstRide?.from.plannedTime != null;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.journeyDetailTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          OeviSpacing.lg,
          OeviSpacing.sm,
          OeviSpacing.lg,
          OeviSpacing.xxl,
        ),
        children: [
          Semantics(
            header: true,
            child: Text(
              '${formatClock(context, j.departure)} – '
              '${formatClock(context, j.arrival)}',
              style: text.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Text(
            '${formatJourneyDuration(l10n, j.duration)} · '
            '${l10n.journeyTransfers(j.transfers)}',
            style: text.bodyLarge,
          ),
          const SizedBox(height: OeviSpacing.lg),
          for (final d in relevant)
            Padding(
              padding: const EdgeInsets.only(bottom: OeviSpacing.md),
              child: DisruptionCard(
                disruption: d,
                now: now,
                onTap: () => unawaited(
                  showDisruptionDetail(
                    context,
                    d,
                    now: now,
                    lineModes: {for (final r in j.rides) r.line: r.mode},
                  ),
                ),
              ),
            ),
          for (final leg in j.legs)
            switch (leg) {
              RideLeg() => _RideCard(leg: leg),
              WalkLeg() => _WalkRow(leg: leg),
            },
          if (canSave) ...[
            const SizedBox(height: OeviSpacing.lg),
            FilledButton.tonalIcon(
              onPressed: () => unawaited(_saveRoutine(context, ref)),
              icon: const Icon(Icons.event_repeat_rounded),
              label: Text(l10n.journeySaveRoutine),
            ),
          ],
        ],
      ),
    );
  }
}

class _RideCard extends StatelessWidget {
  const new({required this.leg});

  final RideLeg leg;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final status = context.oeviColors.status;
    return Card(
      margin: const EdgeInsets.only(bottom: OeviSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(OeviSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TransitPictogram(leg.mode, size: 28),
                const SizedBox(width: OeviSpacing.sm),
                LineBadge(line: leg.line, mode: leg.mode),
                const SizedBox(width: OeviSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.journeyDirection(leg.destination),
                    style: text.titleSmall,
                  ),
                ),
              ],
            ),
            if (leg.cancelled) ...[
              const SizedBox(height: OeviSpacing.sm),
              Text(
                l10n.departureCancelled,
                style: text.titleSmall?.copyWith(color: status.cancelled),
              ),
            ],
            const SizedBox(height: OeviSpacing.md),
            _StopRow(stop: leg.from),
            Padding(
              padding: const EdgeInsets.only(left: 22),
              child: Container(
                width: 3,
                height: 18,
                color: modeColor(leg.mode),
              ),
            ),
            _StopRow(stop: leg.to),
          ],
        ),
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  const new({required this.stop});

  final JourneyStop stop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final status = context.oeviColors.status;
    final planned = stop.plannedTime;
    final delay = stop.delayMinutes ?? 0;
    final quay = stop.quay;
    final semantics = [
      if (planned != null) formatClock(context, planned),
      if (delay > 0) l10n.departureDelayLong(delay),
      stopLabel(l10n, stop),
      if (quay != null && stop.quayChanged)
        l10n.departureQuayChangedLong(quay)
      else if (quay != null)
        l10n.departureQuay(quay),
      if (stop.notServiced) l10n.departureCancelled,
    ].join(', ');
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 58,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (planned != null)
                  Text(
                    formatClock(context, planned),
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                if (delay > 0)
                  Text(
                    l10n.departureDelay(delay),
                    style: text.labelMedium?.copyWith(color: status.delayed),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Text(
              stopLabel(l10n, stop),
              style: text.bodyLarge?.copyWith(
                decoration: stop.notServiced
                    ? TextDecoration.lineThrough
                    : null,
              ),
            ),
          ),
          if (quay != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: stop.quayChanged ? status.delayedContainer : null,
                border: Border.all(
                  color: stop.quayChanged
                      ? status.delayed
                      : Theme.of(context).colorScheme.outlineVariant,
                ),
                borderRadius: BorderRadius.circular(OeviRadius.sm),
              ),
              child: Text(
                l10n.departureQuay(quay),
                style: text.labelLarge?.copyWith(
                  color: stop.quayChanged ? status.delayed : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WalkRow extends StatelessWidget {
  const new({required this.leg});

  final WalkLeg leg;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final minutes = math.max(1, leg.duration.inMinutes);
    final to = stopLabel(l10n, leg.to);
    final from = stopLabel(l10n, leg.from);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OeviSpacing.lg,
        vertical: OeviSpacing.sm,
      ),
      child: Row(
        children: [
          const Icon(Icons.directions_walk_rounded),
          const SizedBox(width: OeviSpacing.sm),
          Expanded(
            child: Text(
              [
                l10n.journeyWalk(minutes),
                if (to.isNotEmpty && to != from) to,
              ].join(' · '),
              style: text.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
