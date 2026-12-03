import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/router.dart';
import 'package:oevi/design_system/theme/oevi_theme.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/features/settings/domain/app_settings.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Wurzel-Widget der App.
class OeviApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final router = ref.watch(routerProvider);
    final language = settings.languageCode;

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: OeviTheme.build(
        accent: settings.accent,
        brightness: Brightness.light,
      ),
      darkTheme: OeviTheme.build(
        accent: settings.accent,
        brightness: Brightness.dark,
      ),
      themeMode: switch (settings.themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      locale: language == null ? null : Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      // Nicht AppLocalizations.localizationsDelegates: Der generierte Code
      // verweist auf die Material-Übersetzungen aus flutter_localizations,
      // die App nutzt aber jene aus material_ui.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}
