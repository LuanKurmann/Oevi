import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/widgets/empty_state.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Haltestellensuche (Platzhalter bis Phase 1).
class SearchScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSearch)),
      body: Center(
        child: SingleChildScrollView(
          child: EmptyState(
            illustration: OeviAssets.mascot('idle'),
            title: l10n.searchComingTitle,
            message: l10n.searchComingMessage,
          ),
        ),
      ),
    );
  }
}
