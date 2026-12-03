import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/theme/oevi_colors.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/empty_state.dart';
import 'package:oevi/design_system/widgets/gentle_float.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Illustrierter Fehler mit „Nochmals versuchen“.
class FailureView extends StatelessWidget {
  const new({required this.failure, required this.onRetry, super.key});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, message) = failureTexts(l10n, failure);
    return EmptyState(
      illustration: failureIllustration(failure),
      title: title,
      message: message,
      actionLabel: l10n.retry,
      actionIcon: Icons.refresh_rounded,
      onAction: onRetry,
    );
  }
}

/// Övi schaut sich suchend um (Laden).
class LookoutOevi extends StatefulWidget {
  const new({required this.label, super.key, this.size = 120});

  final String label;
  final double size;

  @override
  State<LookoutOevi> createState() => _LookoutOeviState();
}

class _LookoutOeviState extends State<LookoutOevi>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.all(OeviSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: widget.size,
            height: widget.size,
            child: RotationTransition(
              turns: Tween(begin: -0.025, end: 0.025).animate(
                CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
              ),
              child: GentleFloat(
                child: OeviIllustration(OeviAssets.mascot('idle')),
              ),
            ),
          ),
          const SizedBox(height: OeviSpacing.md),
          ExcludeSemantics(
            child: Text(
              widget.label,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: OeviSpacing.md),
          const SizedBox(width: 140, child: LinearProgressIndicator()),
        ],
      ),
    ),
  );
}

/// Schmaler Hinweisstreifen (Demo-Modus, veralteter Stand).
class InfoBanner extends StatelessWidget {
  const new({
    required this.icon,
    required this.message,
    super.key,
    this.warning = false,
  });

  final IconData icon;
  final String message;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final colors = context.oeviColors;
    final fg = warning ? colors.status.delayed : colors.status.info;
    final bg = warning
        ? colors.status.delayedContainer
        : colors.neutral.surfaceVariant;
    return Container(
      margin: const EdgeInsets.fromLTRB(
        OeviSpacing.lg,
        OeviSpacing.sm,
        OeviSpacing.lg,
        0,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: OeviSpacing.md,
        vertical: OeviSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(OeviRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 20),
          const SizedBox(width: OeviSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.neutral.ink),
            ),
          ),
        ],
      ),
    );
  }
}
