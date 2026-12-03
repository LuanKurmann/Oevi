import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/widgets/empty_state.dart';
import 'package:oevi/features/oevi_world/presentation/scene_header.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Startseite: Övi-Welt und (später) Favoriten mit nächsten Abfahrten.
class TodayScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SceneHeader()),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: EmptyState(
                illustration: OeviAssets.noFavorites,
                title: l10n.emptyFavoritesTitle,
                message: l10n.emptyFavoritesMessage,
                actionLabel: l10n.emptyFavoritesAction,
                actionIcon: Icons.search_rounded,
                onAction: () => context.go(Routes.search),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
