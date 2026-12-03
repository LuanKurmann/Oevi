import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/widgets/empty_state.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Störungen (Platzhalter bis Phase 4).
class DisruptionsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navDisruptions)),
      body: Center(
        child: SingleChildScrollView(
          child: EmptyState(
            illustration: OeviAssets.noDisruptions,
            title: l10n.noDisruptionsTitle,
            message: l10n.noDisruptionsMessage,
          ),
        ),
      ),
    );
  }
}
