import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/links/legal_links.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Kurzfassung zum Datenschutz, Verantwortlicher und Links zur vollständigen
/// Erklärung und zum Impressum (auf dem Övi-Server, vier Sprachen).
class PrivacyScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context)
        .linkOpenFailed(uri.scheme == 'mailto' ? uri.path : uri.toString());
    var ok = false;
    try {
      ok = await ref.read(linkOpenerProvider)(uri);
    } on Object {
      ok = false;
    }
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(failed)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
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
          Semantics(
            header: true,
            child: Text(l10n.privacyTitle, style: text.headlineMedium),
          ),
          const SizedBox(height: OeviSpacing.md),
          Text(l10n.privacyBody, style: text.bodyLarge),
          const SizedBox(height: OeviSpacing.xl),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(OeviSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.privacyContactTitle,
                      style: text.titleMedium,
                    ),
                  ),
                  const SizedBox(height: OeviSpacing.xs),
                  SelectableText(
                    '${LegalInfo.publisher}, ${l10n.privacyCountry}\n'
                    '${LegalInfo.email}',
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: OeviSpacing.sm),
                  TextButton.icon(
                    onPressed: () =>
                        unawaited(_open(context, ref, LegalInfo.mail())),
                    icon: const Icon(Icons.mail_outline_rounded),
                    label: Text(l10n.privacyMail),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: OeviSpacing.lg),
          FilledButton.tonalIcon(
            onPressed: () =>
                unawaited(_open(context, ref, LegalInfo.privacy(lang))),
            icon: const Icon(Icons.open_in_new_rounded),
            label: Text(l10n.privacyFull),
          ),
          const SizedBox(height: OeviSpacing.sm),
          OutlinedButton.icon(
            onPressed: () =>
                unawaited(_open(context, ref, LegalInfo.imprint(lang))),
            icon: const Icon(Icons.open_in_new_rounded),
            label: Text(l10n.privacyImprint),
          ),
        ],
      ),
    );
  }
}
