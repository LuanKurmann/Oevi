import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Einstieg zu „In der Nähe“ in der Suche: Karte mit pulsierendem Radar.
class NearbyEntry extends StatelessWidget {
  const new({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OeviSpacing.lg,
        OeviSpacing.xs,
        OeviSpacing.lg,
        OeviSpacing.sm,
      ),
      child: Material(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(OeviRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(OeviSpacing.md),
            child: Row(
              children: [
                const ExcludeSemantics(child: PulsingRadarIcon()),
                const SizedBox(width: OeviSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.nearbyTitle,
                        style: text.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        l10n.nearbyEntrySubtitle,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onPrimaryContainer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kleines Radar-Symbol mit einer Welle, die sich ruhig ausbreitet (steht
/// bei „Bewegung reduzieren“ still).
class PulsingRadarIcon extends StatefulWidget {
  const new({super.key, this.size = 48});

  final double size;

  @override
  State<PulsingRadarIcon> createState() => _PulsingRadarIconState();
}

class _PulsingRadarIconState extends State<PulsingRadarIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = widget.size;
    return SizedBox.square(
      dimension: size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: size * (0.45 + 0.55 * t),
                height: size * (0.45 + 0.55 * t),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 1 - t),
                    width: 2,
                  ),
                ),
              ),
              child!,
            ],
          );
        },
        child: Container(
          width: size * 0.62,
          height: size * 0.62,
          decoration: BoxDecoration(
            color: scheme.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.near_me_rounded,
            color: scheme.onPrimary,
            size: size * 0.36,
          ),
        ),
      ),
    );
  }
}
