import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/gentle_float.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';

/// Illustrierter Leerzustand: Bild, Titel, Text und optionale Aktion.
class EmptyState extends StatelessWidget {
  const new({
    required this.illustration,
    required this.title,
    required this.message,
    super.key,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
  });

  final String illustration;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = actionLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OeviSpacing.xl,
        vertical: OeviSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260, maxHeight: 200),
            child: GentleFloat(child: OeviIllustration(illustration)),
          ),
          const SizedBox(height: OeviSpacing.xl),
          Text(title, style: text.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: OeviSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              message,
              style: text.bodyLarge?.copyWith(color: text.bodySmall?.color),
              textAlign: TextAlign.center,
            ),
          ),
          if (label != null && onAction != null) ...[
            const SizedBox(height: OeviSpacing.xl),
            FilledButton.icon(
              onPressed: onAction,
              icon: Icon(actionIcon ?? Icons.arrow_forward_rounded),
              label: Text(label),
            ),
          ],
        ],
      ),
    );
  }
}
