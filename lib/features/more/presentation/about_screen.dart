import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/gentle_float.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// App-Version (in Phase 5 aus dem Build übernommen).
const String appVersion = '0.1.0';

/// Über Övi: Datenquelle, Hinweis „inoffiziell“, Lizenzen.
class AboutScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreAbout)),
      body: ListView(
        padding: const EdgeInsets.all(OeviSpacing.xl),
        children: [
          Center(
            child: SizedBox(
              height: 140,
              child: GentleFloat(
                child: OeviIllustration(OeviAssets.mascot('idle')),
              ),
            ),
          ),
          const SizedBox(height: OeviSpacing.lg),
          Text(
            l10n.appTitle,
            style: text.displayLarge,
            textAlign: TextAlign.center,
          ),
          Text(
            l10n.aboutVersion(appVersion),
            style: text.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: OeviSpacing.xl),
          Text(l10n.aboutDataSource, style: text.bodyLarge),
          const SizedBox(height: OeviSpacing.sm),
          Text(l10n.aboutWeatherSource, style: text.bodyLarge),
          const SizedBox(height: OeviSpacing.sm),
          Text(l10n.aboutUnofficial, style: text.bodyLarge),
          const SizedBox(height: OeviSpacing.xl),
          OutlinedButton.icon(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: l10n.appTitle,
              applicationVersion: appVersion,
            ),
            icon: const Icon(Icons.description_rounded),
            label: Text(l10n.aboutLicenses),
          ),
        ],
      ),
    );
  }
}
