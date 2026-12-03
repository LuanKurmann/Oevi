import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/features/oevi_world/application/scene_provider.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/features/oevi_world/presentation/weather_label.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/features/settings/domain/app_settings.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Sprachnamen in der jeweiligen Sprache (werden bewusst nicht übersetzt).
const Map<String, String> nativeLanguageNames = {
  'de': 'Deutsch',
  'fr': 'Français',
  'it': 'Italiano',
  'en': 'English',
};

/// Darstellung: Akzentfarbe (mit Övi-Vorschau), Hell/Dunkel, Sprache,
/// Wetter-Vorschau der Övi-Welt.
class AppearanceScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final weatherPreview = ref.watch(weatherPreviewProvider);
    final weather = ref.read(weatherPreviewProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreAppearance)),
      body: ListView(
        padding: const EdgeInsets.all(OeviSpacing.xl),
        children: [
          Text(l10n.appearanceAccentTitle, style: text.titleLarge),
          const SizedBox(height: OeviSpacing.lg),
          _MascotPreview(
            accent: settings.accent,
            label: l10n.mascotPreviewSemantics(settings.accent.label(lang)),
          ),
          const SizedBox(height: OeviSpacing.lg),
          Wrap(
            spacing: OeviSpacing.md,
            runSpacing: OeviSpacing.md,
            alignment: WrapAlignment.center,
            children: [
              for (final accent in OeviAccent.values)
                AccentSwatch(
                  accent: accent,
                  label: accent.label(lang),
                  selected: accent == settings.accent,
                  selectedLabel: l10n.accentSelected(accent.label(lang)),
                  onTap: () {
                    unawaited(HapticFeedback.selectionClick());
                    unawaited(controller.setAccent(accent));
                  },
                ),
            ],
          ),
          const SizedBox(height: OeviSpacing.xxl),
          Text(l10n.appearanceThemeTitle, style: text.titleLarge),
          const SizedBox(height: OeviSpacing.md),
          SegmentedButton<AppThemeMode>(
            segments: [
              ButtonSegment(
                value: AppThemeMode.system,
                icon: const Icon(Icons.brightness_auto_rounded),
                label: Text(l10n.appearanceThemeSystem),
              ),
              ButtonSegment(
                value: AppThemeMode.light,
                icon: const Icon(Icons.light_mode_rounded),
                label: Text(l10n.appearanceThemeLight),
              ),
              ButtonSegment(
                value: AppThemeMode.dark,
                icon: const Icon(Icons.dark_mode_rounded),
                label: Text(l10n.appearanceThemeDark),
              ),
            ],
            selected: {settings.themeMode},
            showSelectedIcon: false,
            onSelectionChanged: (s) => controller.setThemeMode(s.first),
          ),
          const SizedBox(height: OeviSpacing.xxl),
          Text(l10n.appearanceLanguageTitle, style: text.titleLarge),
          const SizedBox(height: OeviSpacing.md),
          Wrap(
            spacing: OeviSpacing.sm,
            runSpacing: OeviSpacing.sm,
            children: [
              ChoiceChip(
                label: Text(l10n.appearanceLanguageSystem),
                selected: settings.languageCode == null,
                onSelected: (_) => controller.setLanguage(null),
              ),
              for (final code in supportedLanguageCodes)
                ChoiceChip(
                  label: Text(nativeLanguageNames[code]!),
                  selected: settings.languageCode == code,
                  onSelected: (_) => controller.setLanguage(code),
                ),
            ],
          ),
          const SizedBox(height: OeviSpacing.xxl),
          Text(l10n.appearanceWeatherTitle, style: text.titleLarge),
          const SizedBox(height: OeviSpacing.xs),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.cloud_sync_rounded),
            title: Text(l10n.appearanceLiveWeather),
            subtitle: Text(l10n.appearanceLiveWeatherHint),
            value: settings.liveWeather,
            onChanged: (on) => controller.setLiveWeather(enabled: on),
          ),
          const SizedBox(height: OeviSpacing.sm),
          Text(l10n.appearanceWeatherHint, style: text.bodyMedium),
          const SizedBox(height: OeviSpacing.md),
          Wrap(
            spacing: OeviSpacing.sm,
            runSpacing: OeviSpacing.sm,
            children: [
              ChoiceChip(
                label: Text(l10n.weatherAuto),
                selected: weatherPreview == null,
                onSelected: (_) => weather.select(null),
              ),
              for (final w in WeatherCondition.values)
                ChoiceChip(
                  avatar: Icon(weatherIcon(w), size: 18),
                  label: Text(weatherLabel(l10n, w)),
                  selected: weatherPreview == w,
                  onSelected: (_) => weather.select(w),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MascotPreview extends StatelessWidget {
  const new({required this.accent, required this.label});

  final OeviAccent accent;
  final String label;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      height: 150,
      child: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : OeviMotionTokens.medium,
        switchInCurve: OeviMotionTokens.bounce,
        switchOutCurve: OeviMotionTokens.standard,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: OeviIllustration(
          OeviAssets.mascotForAccent(accent),
          key: ValueKey(accent),
          semanticLabel: label,
        ),
      ),
    );
  }
}

/// Runder Farbknopf für eine Akzentfarbe (Tap-Fläche ≥ 48 dp).
class AccentSwatch extends StatelessWidget {
  const new({
    required this.accent,
    required this.label,
    required this.selected,
    required this.selectedLabel,
    required this.onTap,
    super.key,
  });

  final OeviAccent accent;
  final String label;
  final bool selected;
  final String selectedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label: selected ? selectedLabel : label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(OeviSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: OeviMotionTokens.short,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.seed,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? outline : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check_rounded, color: Colors.white)
                    : null,
              ),
              const SizedBox(height: OeviSpacing.xs),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
