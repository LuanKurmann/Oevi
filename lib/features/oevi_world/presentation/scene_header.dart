import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/live_refresh.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/oevi_world/application/scene_provider.dart';
import 'package:oevi/features/oevi_world/domain/scene.dart';
import 'package:oevi/features/oevi_world/presentation/animated_scene.dart';
import 'package:oevi/features/oevi_world/presentation/weather_label.dart';
import 'package:oevi/features/weather/application/weather_providers.dart';
import 'package:oevi/features/weather/domain/weather_report.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Kopfillustration „Övi-Welt“ mit tageszeitabhängiger Begrüssung und –
/// bei echtem Wetter – einer kleinen Plakette mit der Temperatur.
class SceneHeader extends ConsumerWidget {
  const new({super.key});

  /// Seitenverhältnis der Szenen-SVGs (390 × 220).
  static const double aspectRatio = AnimatedScene.aspectRatio;

  /// So oft schaut die Kopfszene nach neuem Wetter (der Cache fragt
  /// höchstens stündlich wirklich nach).
  static const Duration weatherCheck = Duration(minutes: 15);

  @override
  Widget build(BuildContext context, WidgetRef ref) => LiveRefresh(
    tick: const Duration(minutes: 1),
    refreshEvery: weatherCheck,
    onRefresh: () => ref.invalidate(liveWeatherProvider),
    builder: (context) => _content(context, ref),
  );

  Widget _content(BuildContext context, WidgetRef ref) {
    final scene = ref.watch(sceneProvider);
    final preview = ref.watch(weatherPreviewProvider);
    final live = ref.watch(liveWeatherProvider).value;
    final l10n = AppLocalizations.of(context);
    final greeting = switch (scene.phase) {
      DayPhase.dawn => l10n.greetingMorning,
      DayPhase.day => l10n.greetingDay,
      DayPhase.dusk => l10n.greetingEvening,
      DayPhase.night => l10n.greetingNight,
    };
    // Plakette nur für echtes Wetter, nicht für die Vorschau.
    final report = preview == null ? live : null;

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
                AnimatedScene(
                  scene: scene,
                  semanticLabel:
                      '${l10n.sceneSemantics}. ${weatherLabel(l10n, scene.weather)}',
                ),
                Positioned(
                  top: MediaQuery.paddingOf(context).top + OeviSpacing.sm,
                  right: OeviSpacing.md,
                  child: AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 400),
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutBack,
                      ),
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: report == null
                        ? const SizedBox.shrink()
                        : WeatherBadge(
                            key: ValueKey(report),
                            report: report,
                            place: _placeName(ref),
                          ),
                  ),
                ),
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

  static String? _placeName(WidgetRef ref) => ref
      .watch(favoritesProvider)
      .where((f) => f.stop.hasPosition)
      .firstOrNull
      ?.stop
      .name;
}

/// Kleine Plakette „☁ 4°“ über der Szene.
class WeatherBadge extends StatelessWidget {
  const new({required this.report, super.key, this.place});

  final WeatherReport report;

  /// Name der Lieblingshaltestelle, für die das Wetter gilt.
  final String? place;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final temp = report.temperature?.round();
    final condition = weatherLabel(l10n, report.condition);
    final label = temp == null
        ? l10n.weatherBadgeSemanticsNoTemp(condition, place ?? '')
        : l10n.weatherBadgeSemantics(condition, temp, place ?? '');
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(OeviRadius.pill),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OeviSpacing.md,
            vertical: OeviSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                weatherIcon(report.condition),
                size: 18,
                color: const Color(0xFF1F2A33),
              ),
              if (temp != null) ...[
                const SizedBox(width: OeviSpacing.xs),
                Text(
                  l10n.weatherTemperature(temp),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF1F2A33),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
