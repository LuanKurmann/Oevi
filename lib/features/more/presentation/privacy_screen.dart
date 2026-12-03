import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Kurzfassung zum Datenschutz (die vollständige Erklärung folgt vor dem
/// Release, siehe docs/KONZEPT.md §6).
class PrivacyScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.morePrivacy)),
      body: ListView(
        padding: const EdgeInsets.all(OeviSpacing.xl),
        children: [
          Center(
            child: SizedBox(
              height: 140,
              child: OeviIllustration(OeviAssets.mascot('happy')),
            ),
          ),
          const SizedBox(height: OeviSpacing.xl),
          Text(l10n.privacyTitle, style: text.headlineMedium),
          const SizedBox(height: OeviSpacing.md),
          Text(l10n.privacyBody, style: text.bodyLarge),
        ],
      ),
    );
  }
}
