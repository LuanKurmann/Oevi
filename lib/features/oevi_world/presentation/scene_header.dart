import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/features/oevi_world/application/scene_provider.dart';
import 'package:oevi/features/oevi_world/domain/scene.dart';
import 'package:oevi/features/oevi_world/presentation/driving_oevi.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Kopfillustration „Övi-Welt“ mit tageszeitabhängiger Begrüssung.
class SceneHeader extends ConsumerWidget {
  const new({super.key});

  /// Seitenverhältnis der Szenen-SVGs (390 × 220).
  static const double aspectRatio = 390 / 220;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scene = ref.watch(sceneProvider);
    final l10n = AppLocalizations.of(context);
    final greeting = switch (scene.phase) {
      DayPhase.dawn => l10n.greetingMorning,
      DayPhase.day => l10n.greetingDay,
      DayPhase.dusk => l10n.greetingEvening,
      DayPhase.night => l10n.greetingNight,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(OeviRadius.xl),
          ),
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: Stack(
              fit: StackFit.expand,
              children: [
                OeviIllustration(
                  OeviAssets.sceneBackground(scene.assetName),
                  semanticLabel: l10n.sceneSemantics,
                  fit: BoxFit.cover,
                ),
                DrivingOevi(sleeping: scene.mascotSleeping),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            OeviSpacing.xl,
            OeviSpacing.lg,
            OeviSpacing.xl,
            0,
          ),
          child: Semantics(
            header: true,
            child: Text(
              greeting,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
      ],
    );
  }
}
