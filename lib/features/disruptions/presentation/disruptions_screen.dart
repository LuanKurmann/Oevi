import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/empty_state.dart';
import 'package:oevi/design_system/widgets/live_refresh.dart';
import 'package:oevi/design_system/widgets/staggered_entrance.dart';
import 'package:oevi/features/departures/presentation/status_views.dart';
import 'package:oevi/features/disruptions/application/disruption_providers.dart';
import 'package:oevi/features/disruptions/domain/affected_disruption.dart';
import 'package:oevi/features/disruptions/presentation/disruption_card.dart';
import 'package:oevi/features/disruptions/presentation/disruption_sheet.dart';
import 'package:oevi/features/disruptions/presentation/resolved_card.dart';
import 'package:oevi/features/disruptions/presentation/swiss_disruptions_screen.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Störungen an den Lieblingshaltestellen (Konzept §3.1 C).
class DisruptionsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hasFavorites = ref.watch(favoritesProvider).isNotEmpty;
    final result = ref.watch(favoriteDisruptionsProvider);
    final resolved = ref.watch(resolvedDisruptionsProvider);
    final favoriteTitles = {
      for (final f in ref.watch(favoritesProvider)) f.id: f.title,
    };
    final resolvedCards = [
      for (final r in resolved)
        Padding(
          padding: const EdgeInsets.only(bottom: OeviSpacing.md),
          child: ResolvedCard(
            key: ValueKey('resolved-${r.disruption.id}'),
            disruption: r.disruption,
            footer: r.favoriteIds.isEmpty
                ? null
                : l10n.disruptionAffected(
                    r.favoriteIds
                        .map((id) => favoriteTitles[id] ?? id)
                        .join(', '),
                  ),
            onDismiss: () => unawaited(
              ref
                  .read(resolvedDisruptionsProvider.notifier)
                  .dismiss(r.disruption.id),
            ),
          ),
        ),
    ];
    final demo = ref.watch(isDemoModeProvider);

    Future<void> refresh() async {
      ref
        ..invalidate(favoriteDisruptionsProvider)
        ..invalidate(swissDisruptionsProvider);
      await ref.read(favoriteDisruptionsProvider.future);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navDisruptions)),
      body: LiveRefresh(
        onRefresh: () => ref.invalidate(favoriteDisruptionsProvider),
        builder: (context) {
          final now = ref.read(clockProvider)();
          final content = switch ((hasFavorites, result)) {
            (false, _) => _centered(
              EmptyState(
                illustration: OeviAssets.noFavorites,
                title: l10n.disruptionsNoFavoritesTitle,
                message: l10n.disruptionsNoFavoritesMessage,
                actionLabel: l10n.emptyFavoritesAction,
                actionIcon: Icons.search_rounded,
                onAction: () => context.go(Routes.search),
              ),
            ),
            (_, AsyncData(value: Ok(value: (items: final list, complete: _))))
                when list.isEmpty && resolvedCards.isEmpty =>
              _centered(
                EmptyState(
                  illustration: OeviAssets.noDisruptions,
                  title: l10n.noDisruptionsTitle,
                  message: l10n.noDisruptionsMessage,
                ),
              ),
            (
              _,
              AsyncData(value: Ok(value: (items: final list, complete: _))),
            ) =>
              _List(items: list, now: now, header: resolvedCards),
            (_, AsyncData(value: Err(:final failure))) => _centered(
              FailureView(
                failure: failure,
                onRetry: () => ref.invalidate(favoriteDisruptionsProvider),
              ),
            ),
            _ => _centered(LookoutOevi(label: l10n.disruptionsLoading)),
          };
          return Column(
            children: [
              if (demo)
                InfoBanner(
                  icon: Icons.science_outlined,
                  message: l10n.demoBanner,
                ),
              const SwissDisruptionsEntry(),
              Expanded(
                child: RefreshIndicator(onRefresh: refresh, child: content),
              ),
            ],
          );
        },
      ),
    );
  }

  static Widget _centered(Widget child) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(child: child),
      ),
    ),
  );
}

class _List extends StatelessWidget {
  const new({required this.items, required this.now, this.header = const []});

  final List<AffectedDisruption> items;
  final DateTime now;

  /// Behobene Störungen oben.
  final List<Widget> header;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(OeviSpacing.lg),
      children: [
        ...header,
        if (items.isEmpty)
          EmptyState(
            illustration: OeviAssets.noDisruptions,
            title: l10n.noDisruptionsTitle,
            message: l10n.noDisruptionsMessage,
          ),
        for (final (i, item) in items.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: OeviSpacing.md),
            child: StaggeredEntrance(
              index: i,
              child: DisruptionCard(
                disruption: item.disruption,
                now: now,
                footer: l10n.disruptionAffects(
                  item.favorites.map((f) => f.title).join(', '),
                ),
                onTap: () => unawaited(
                  showDisruptionDetail(
                    context,
                    item.disruption,
                    now: now,
                    lineModes: item.lineModes,
                  ),
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: OeviSpacing.sm),
          child: Text(
            l10n.disruptionsSourceHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
