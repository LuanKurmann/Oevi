import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/theme/oevi_colors.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/gentle_float.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/disruptions/presentation/disruption_visuals.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Zeigt alle Angaben zu [disruption] in einem Blatt von unten.
Future<void> showDisruptionDetail(
  BuildContext context,
  Disruption disruption, {
  required DateTime now,
  Map<String, TransitMode> lineModes = const {},
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.75,
    minChildSize: 0.4,
    maxChildSize: 0.95,
    builder: (context, controller) => DisruptionDetail(
      disruption: disruption,
      now: now,
      lineModes: lineModes,
      controller: controller,
    ),
  ),
);

/// Inhalt des Detailblatts.
class DisruptionDetail extends StatelessWidget {
  const new({
    required this.disruption,
    required this.now,
    super.key,
    this.lineModes = const {},
    this.controller,
  });

  final Disruption disruption;
  final DateTime now;
  final Map<String, TransitMode> lineModes;
  final ScrollController? controller;

  /// So viele Haltestellen werden aufgezählt.
  static const int maxStops = 8;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final status = context.oeviColors.status;
    final d = disruption;
    final active = d.isActiveAt(now.toUtc());

    Widget section(String title, String? body) => body == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: OeviSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: text.titleSmall),
                ),
                const SizedBox(height: OeviSpacing.xs),
                Text(body, style: text.bodyLarge),
              ],
            ),
          );

    final stops = d.stops.take(maxStops).toList();
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(
        OeviSpacing.xl,
        0,
        OeviSpacing.xl,
        OeviSpacing.xxl,
      ),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(OeviRadius.lg),
          child: AspectRatio(
            aspectRatio: 280 / 220,
            child: GentleFloat(
              child: OeviIllustration(
                causeIllustration(d.cause),
                semanticLabel: causeLabel(l10n, d.cause),
              ),
            ),
          ),
        ),
        const SizedBox(height: OeviSpacing.lg),
        Wrap(
          spacing: OeviSpacing.sm,
          runSpacing: OeviSpacing.xs,
          children: [
            Chip(
              avatar: Icon(causeIcon(d.cause), size: 18),
              label: Text(causeLabel(l10n, d.cause)),
            ),
            Chip(
              label: Text(
                d.planned ? l10n.disruptionPlanned : l10n.disruptionUnplanned,
              ),
            ),
          ],
        ),
        const SizedBox(height: OeviSpacing.md),
        Text(d.title, style: text.headlineSmall),
        const SizedBox(height: OeviSpacing.xs),
        Text(
          disruptionStatus(context, d, now),
          style: text.titleSmall?.copyWith(
            color: active
                ? (d.severe ? status.cancelled : status.delayed)
                : text.bodySmall?.color,
          ),
        ),
        section(l10n.disruptionReason, d.reason),
        section(l10n.disruptionConsequence, d.consequence),
        section(l10n.disruptionRecommendation, d.recommendation),
        section(l10n.disruptionDescription, d.description),
        section(l10n.disruptionDuration, d.duration),
        if (d.lines.isNotEmpty) ...[
          const SizedBox(height: OeviSpacing.lg),
          Semantics(
            header: true,
            child: Text(l10n.disruptionLines, style: text.titleSmall),
          ),
          const SizedBox(height: OeviSpacing.sm),
          Semantics(
            label: d.lines.join(', '),
            child: Wrap(
              spacing: OeviSpacing.sm,
              runSpacing: OeviSpacing.sm,
              children: [
                for (final line in d.lines)
                  LineBadge(
                    line: line,
                    mode: lineModes[line] ?? TransitMode.other,
                  ),
              ],
            ),
          ),
        ],
        if (stops.isNotEmpty) ...[
          const SizedBox(height: OeviSpacing.lg),
          Semantics(
            header: true,
            child: Text(l10n.disruptionStops, style: text.titleSmall),
          ),
          const SizedBox(height: OeviSpacing.xs),
          Text(
            [
              ...stops,
              if (d.stops.length > stops.length)
                l10n.disruptionMoreStops(d.stops.length - stops.length),
            ].join(' · '),
            style: text.bodyLarge,
          ),
        ],
      ],
    );
  }
}
