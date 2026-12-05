import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Einstellungen und Informationen.
class MoreScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = [
      (
        Icons.event_repeat_rounded,
        l10n.moreRoutines,
        l10n.moreRoutinesSubtitle,
        Routes.routines,
      ),
      (
        Icons.palette_rounded,
        l10n.moreAppearance,
        l10n.moreAppearanceSubtitle,
        Routes.appearance,
      ),
      (
        Icons.shield_rounded,
        l10n.morePrivacy,
        l10n.morePrivacySubtitle,
        Routes.privacy,
      ),
      (
        Icons.info_rounded,
        l10n.moreAbout,
        l10n.moreAboutSubtitle,
        Routes.about,
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: ListView(
        padding: const EdgeInsets.all(OeviSpacing.lg),
        children: [
          Card(
            child: Column(
              children: [
                for (final (icon, title, subtitle, route) in entries)
                  ListTile(
                    leading: Icon(
                      icon,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(title),
                    subtitle: Text(subtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.go(route),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
