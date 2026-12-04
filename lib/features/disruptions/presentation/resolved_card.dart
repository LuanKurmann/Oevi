import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/theme/oevi_colors.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Eine behobene Störung: Die Schranke ist oben, Övi fährt weiter, ein
/// grüner Haken ploppt auf. Bei „Bewegung reduzieren“ ist alles sofort da.
class ResolvedCard extends StatefulWidget {
  const new({
    required this.disruption,
    required this.onDismiss,
    super.key,
    this.footer,
  });

  final Disruption disruption;
  final VoidCallback onDismiss;

  /// Z. B. „Betraf Zuhause“.
  final String? footer;

  static const Duration duration = Duration(milliseconds: 1100);

  @override
  State<ResolvedCard> createState() => _ResolvedCardState();
}

class _ResolvedCardState extends State<ResolvedCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: ResolvedCard.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final green = context.oeviColors.status.onTime;
    final d = widget.disruption;

    // Övi rollt herein, danach ploppt der Haken auf.
    final drive = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.6, curve: Curves.easeOutCubic),
    );
    final check = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 1, curve: Curves.elasticOut),
    );

    return Semantics(
      container: true,
      label: [
        l10n.disruptionResolved,
        d.title,
        l10n.disruptionResolvedMessage,
        ?widget.footer,
      ].join('. '),
      child: Material(
        color: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OeviRadius.md),
          side: BorderSide(color: green, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(OeviSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: SizedBox(
                  width: 72,
                  height: 56,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(OeviRadius.sm),
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(-0.25, 0),
                            end: Offset.zero,
                          ).animate(drive),
                          child: OeviIllustration(
                            OeviAssets.disruption('resolved'),
                            width: 72,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        right: -6,
                        top: -6,
                        child: ScaleTransition(
                          scale: check,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: green,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: OeviSpacing.md),
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.disruptionResolved,
                        style: text.labelMedium?.copyWith(
                          color: green,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        d.title,
                        style: text.titleSmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        l10n.disruptionResolvedMessage,
                        style: text.bodySmall,
                      ),
                      if (widget.footer case final f?)
                        Text(f, style: text.bodySmall),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.disruptionDismiss,
                onPressed: widget.onDismiss,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
