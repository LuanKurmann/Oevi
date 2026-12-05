import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/empty_state.dart';
import 'package:oevi/design_system/widgets/staggered_entrance.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/favorites/presentation/favorite_card.dart';
import 'package:oevi/features/oevi_world/presentation/scene_header.dart';
import 'package:oevi/features/routines/presentation/routine_card.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Startseite: Övi-Welt, laufende Routinen und Favoriten mit den nächsten Abfahrten. Karten
/// lassen sich durch langes Drücken und Ziehen umsortieren.
class TodayScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SceneHeader()),
          // Laufende Pendel-Routinen zuerst (Konzept §3.2: „Heute“).
          const SliverToBoxAdapter(child: TodayRoutines()),
          if (favorites.isEmpty)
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
            )
          else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OeviSpacing.lg,
                  OeviSpacing.lg,
                  OeviSpacing.lg,
                  OeviSpacing.md,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.favoritesTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
            ),
            SliverReorderableList(
              itemCount: favorites.length,
              onReorderStart: (_) => unawaited(HapticFeedback.mediumImpact()),
              onReorderItem: (from, to) => unawaited(
                ref.read(favoritesProvider.notifier).reorder(from, to),
              ),
              proxyDecorator: (child, _, animation) => AnimatedBuilder(
                animation: animation,
                builder: (context, child) => Transform.scale(
                  scale: 1 + 0.03 * animation.value,
                  child: Material(
                    color: Colors.transparent,
                    elevation: 8 * animation.value,
                    shadowColor: Colors.black26,
                    borderRadius: BorderRadius.circular(OeviRadius.lg),
                    child: child,
                  ),
                ),
                child: child,
              ),
              itemBuilder: (context, i) => ReorderableDelayedDragStartListener(
                key: ValueKey(favorites[i].id),
                index: i,
                child: StaggeredEntrance(
                  index: i,
                  child: FavoriteCard(
                    favorite: favorites[i],
                    index: i,
                    count: favorites.length,
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: OeviSpacing.xl)),
          ],
        ],
      ),
    );
  }
}
