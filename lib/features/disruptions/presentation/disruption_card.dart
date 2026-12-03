import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/theme/oevi_colors.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/disruptions/presentation/disruption_visuals.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Kompakte Karte einer Störung: Illustration, Titel, Status. Laufende
/// Störungen sind warm eingefärbt, geplante neutral.
class DisruptionCard extends StatelessWidget {
  const new({
    required this.disruption,
    required this.now,
    required this.onTap,
    super.key,
    this.footer,
  });

  final Disruption disruption;
  final DateTime now;
  final VoidCallback onTap;

  /// Zusätzliche Zeile (z. B. betroffene Favoriten).
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final status = context.oeviColors.status;
    final d = disruption;
    final active = d.isActiveAt(now.toUtc());
    final background = d.severe && active
        ? status.cancelledContainer
        : active
        ? status.delayedContainer
        : scheme.surfaceContainerHigh;
    final accent = d.severe && active
        ? status.cancelled
        : active
        ? status.delayed
        : scheme.onSurfaceVariant;
    final statusText = disruptionStatus(context, d, now);

    return Semantics(
      button: true,
      hint: l10n.disruptionOpenHint,
      label: [
        causeLabel(l10n, d.cause),
        d.title,
        statusText,
        ?footer,
      ].join('. '),
      excludeSemantics: true,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(OeviRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(OeviSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(OeviRadius.sm),
                  child: SizedBox(
                    width: 72,
                    height: 56,
                    child: OeviIllustration(
                      causeIllustration(d.cause),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: OeviSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(causeIcon(d.cause), size: 16, color: accent),
                          const SizedBox(width: OeviSpacing.xs),
                          Expanded(
                            child: Text(
                              statusText,
                              style: text.labelMedium?.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        d.title,
                        style: text.titleSmall,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (footer case final f?) ...[
                        const SizedBox(height: 2),
                        Text(f, style: text.bodySmall),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
