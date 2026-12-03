import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/theme/oevi_colors.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_time.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Eine Zeile der Abfahrtstafel: Linie, Ziel, Gleis, Countdown.
///
/// Für den Screenreader wird die Zeile zu einem Satz zusammengefasst
/// („Tram 9 nach Wabern, in 3 Minuten, 2 Minuten später, Kante B“).
class DepartureTile extends StatelessWidget {
  const new({
    required this.departure,
    required this.now,
    super.key,
    this.dense = false,
    this.onDisruptionTap,
  });

  final Departure departure;
  final DateTime now;

  /// Öffnet die Störungsmeldung dieser Fahrt (Zeile wird antippbar).
  final VoidCallback? onDisruptionTap;

  /// Kompakte Darstellung (Favoriten-Karten).
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.oeviColors.status;
    final text = Theme.of(context).textTheme;
    final d = departure;
    final time = departureTime(d, now);
    final quay = d.quay;
    final delay = d.cancelled ? 0 : d.delayMinutes;

    final quayLabel = quay == null
        ? null
        : hasPlatforms(d.mode)
        ? l10n.departureQuay(quay)
        : l10n.departureEdge(quay);

    final semantics = [
      l10n.departureSemantics(modeLabel(l10n, d.mode), d.line, d.destination),
      if (d.cancelled)
        l10n.departureCancelled
      else ...[
        switch (time) {
          DepartsNow() => l10n.departureNow,
          DepartsIn(:final minutes) => l10n.departureInMinutesLong(minutes),
          DepartsAt(time: final t) => l10n.departureAtLong(
            formatClock(context, t),
          ),
        },
        if (delay > 0) l10n.departureDelayLong(delay),
      ],
      if (d.quayChanged)
        l10n.departureQuayChangedLong(quayLabel!)
      else
        ?quayLabel,
      if (d.hasDisruption) l10n.departureDisruption,
    ].join(', ');

    final destination = Text(
      d.destination,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (dense ? text.titleSmall : text.titleMedium)?.copyWith(
        decoration: d.cancelled ? TextDecoration.lineThrough : null,
        color: d.cancelled ? text.bodySmall?.color : null,
      ),
    );

    final details = <Widget>[
      if (quayLabel != null)
        _QuayChip(label: quayLabel, changed: d.quayChanged),
      if (d.quayChanged)
        Text(
          l10n.departureQuayChanged,
          style: text.labelMedium?.copyWith(color: colors.delayed),
        ),
      if (d.hasDisruption)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning_amber_rounded, size: 16, color: colors.delayed),
            const SizedBox(width: 2),
            Text(
              l10n.departureDisruption,
              style: text.labelMedium?.copyWith(color: colors.delayed),
            ),
          ],
        ),
    ];

    final tile = MergeSemantics(
      child: Semantics(
        label: semantics,
        hint: onDisruptionTap == null ? null : l10n.disruptionOpenHint,
        excludeSemantics: true,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: dense ? 0 : OeviSpacing.lg,
            vertical: dense ? OeviSpacing.xs : OeviSpacing.sm,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: LineBadge(line: d.line, mode: d.mode),
                ),
              ),
              const SizedBox(width: OeviSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    destination,
                    if (details.isNotEmpty && !dense) ...[
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: OeviSpacing.sm,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: details,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: OeviSpacing.sm),
              if (dense && quayLabel != null) ...[
                _QuayChip(label: quayLabel, changed: d.quayChanged),
                const SizedBox(width: OeviSpacing.sm),
              ],
              _TimeLabel(time: time, delay: delay, cancelled: d.cancelled),
            ],
          ),
        ),
      ),
    );
    final tap = onDisruptionTap;
    return tap == null ? tile : InkWell(onTap: tap, child: tile);
  }
}

class _QuayChip extends StatelessWidget {
  const new({required this.label, required this.changed});
  final String label;
  final bool changed;

  @override
  Widget build(BuildContext context) {
    final colors = context.oeviColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: changed
            ? colors.status.delayedContainer
            : colors.neutral.surfaceVariant,
        borderRadius: BorderRadius.circular(OeviRadius.xs),
        border: changed ? Border.all(color: colors.status.delayed) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (changed) ...[
            Icon(
              Icons.swap_horiz_rounded,
              size: 14,
              color: colors.status.delayed,
            ),
            const SizedBox(width: 2),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: changed ? colors.status.delayed : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Countdown bzw. Uhrzeit rechts; neue Werte rollen von unten herein.
class _TimeLabel extends StatelessWidget {
  const new({required this.time, required this.delay, required this.cancelled});

  final DepartureTime time;
  final int delay;
  final bool cancelled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = context.oeviColors.status;
    final text = Theme.of(context).textTheme;

    if (cancelled) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: status.cancelledContainer,
          borderRadius: BorderRadius.circular(OeviRadius.pill),
        ),
        child: Text(
          l10n.departureCancelled,
          style: text.labelMedium?.copyWith(
            color: status.cancelled,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    final main = switch (time) {
      DepartsNow() => l10n.departureNow,
      DepartsIn(:final minutes) => l10n.departureInMinutes(minutes),
      DepartsAt(time: final t) => formatClock(context, t),
    };
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final mainText = Text(
      main,
      key: ValueKey(main),
      style: text.titleMedium?.copyWith(
        fontWeight: FontWeight.w800,
        color: time is DepartsNow
            ? Theme.of(context).colorScheme.primary
            : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (reduceMotion)
          mainText
        else
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => ClipRect(
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.6),
                  end: Offset.zero,
                ).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
            ),
            child: mainText,
          ),
        if (delay > 0)
          Text(
            l10n.departureDelay(delay),
            style: text.labelMedium?.copyWith(
              color: status.delayed,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}
