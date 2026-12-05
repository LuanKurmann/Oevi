import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/empty_state.dart';
import 'package:oevi/design_system/widgets/live_refresh.dart';
import 'package:oevi/design_system/widgets/staggered_entrance.dart';
import 'package:oevi/features/departures/application/departure_board_controller.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/departures/presentation/departure_tile.dart';
import 'package:oevi/features/departures/presentation/direction_sheet.dart';
import 'package:oevi/features/departures/presentation/status_views.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/disruptions/presentation/disruption_card.dart';
import 'package:oevi/features/disruptions/presentation/disruption_sheet.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/favorites/presentation/favorite_toggle.dart';
import 'package:oevi/features/routines/presentation/routine_editor.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Abfahrtstafel einer Haltestelle mit Filter, Pull-to-Refresh und
/// automatischer Aktualisierung (alle 30 s, nur solange sichtbar).
class DepartureBoardScreen extends ConsumerStatefulWidget {
  const new({required this.stop, super.key});

  final Stop stop;

  @override
  ConsumerState<DepartureBoardScreen> createState() =>
      _DepartureBoardScreenState();
}

class _DepartureBoardScreenState extends ConsumerState<DepartureBoardScreen> {
  late DepartureFilter _filter =
      ref
          .read(favoritesProvider)
          .where((f) => f.id == widget.stop.id)
          .map((f) => f.filter)
          .firstOrNull ??
      DepartureFilter.none;

  Future<void> _refresh() =>
      ref.read(departureBoardProvider(widget.stop.id).notifier).refresh();

  void _setFilter(DepartureFilter filter) {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _filter = filter);
    // Ist die Haltestelle ein Favorit, merkt er sich den Filter.
    final favorites = ref.read(favoritesProvider);
    final favorite = favorites.where((f) => f.id == widget.stop.id).firstOrNull;
    if (favorite != null) {
      unawaited(
        ref
            .read(favoritesProvider.notifier)
            .update(favorite.copyWith(filter: filter)),
      );
    }
  }

  /// Neue Routine mit dieser Haltestelle und dem aktuellen Filter.
  Future<void> _saveRoutine() {
    final favorite =
        ref
            .read(favoritesProvider)
            .where((f) => f.id == widget.stop.id)
            .firstOrNull ??
        Favorite(stop: widget.stop);
    return showRoutineEditor(
      context,
      newRoutineDraft(ref, favorite, filter: _filter),
      isNew: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final board = ref.watch(departureBoardProvider(widget.stop.id));
    final demo = ref.watch(isDemoModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.stop.name),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: () => unawaited(_refresh()),
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: l10n.boardSaveRoutine,
            onPressed: () => unawaited(_saveRoutine()),
            icon: const Icon(Icons.event_repeat_rounded),
          ),
          FavoriteToggle(stop: widget.stop, filter: _filter),
          const SizedBox(width: OeviSpacing.xs),
        ],
      ),
      body: LiveRefresh(
        onRefresh: () => unawaited(_refresh()),
        builder: (context) {
          final now = ref.read(clockProvider)();
          return RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (demo)
                  SliverToBoxAdapter(
                    child: InfoBanner(
                      icon: Icons.science_outlined,
                      message: l10n.demoBanner,
                    ),
                  ),
                ...switch (board) {
                  AsyncData(value: Ok(value: final b)) => _boardSlivers(
                    context,
                    b.upcoming(now),
                    now,
                  ),
                  AsyncData(value: Err(:final failure)) => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: FailureView(
                          failure: failure,
                          onRetry: () => unawaited(_refresh()),
                        ),
                      ),
                    ),
                  ],
                  _ => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: LookoutOevi(label: l10n.boardLoading),
                      ),
                    ),
                  ],
                },
              ],
            ),
          );
        },
      ),
    );
  }

  void _showDisruption(Disruption d, DepartureBoard board, DateTime now) =>
      unawaited(
        showDisruptionDetail(
          context,
          d,
          now: now,
          lineModes: {for (final dep in board.departures) dep.line: dep.mode},
        ),
      );

  List<Widget> _boardSlivers(
    BuildContext context,
    DepartureBoard board,
    DateTime now,
  ) {
    final l10n = AppLocalizations.of(context);
    final modes = modesOf(board.departures);
    final directions = directionsOf(board.departures);
    final shown = _filter.apply(board.departures);
    final stamp = formatClock(context, board.fetchedAt);

    return [
      if (board.isStale)
        SliverToBoxAdapter(
          child: InfoBanner(
            icon: Icons.cloud_off_rounded,
            warning: true,
            message: l10n.boardOfflineBanner(stamp),
          ),
        ),
      if (board.disruptions.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              OeviSpacing.lg,
              OeviSpacing.md,
              OeviSpacing.lg,
              0,
            ),
            child: Column(
              children: [
                for (final (i, d) in board.disruptions.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: OeviSpacing.sm),
                    child: StaggeredEntrance(
                      index: i,
                      child: DisruptionCard(
                        disruption: d,
                        now: now,
                        onTap: () => _showDisruption(d, board, now),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      if (modes.length > 1 || directions.length > 1 || _filter.isActive)
        SliverToBoxAdapter(
          child: _ModeFilterBar(
            modes: modes,
            filter: _filter,
            onChanged: _setFilter,
            onDirections: directions.length > 1 || _filter.directions.isNotEmpty
                ? () => unawaited(
                    showDirectionSheet(
                      context,
                      directions: directions,
                      filter: _filter,
                      onChanged: _setFilter,
                    ),
                  )
                : null,
          ),
        ),
      if (board.departures.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: EmptyState(
              illustration: OeviAssets.mascot('sleeping'),
              title: l10n.boardEmptyTitle,
              message: l10n.boardEmptyMessage,
            ),
          ),
        )
      else if (shown.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: EmptyState(
              illustration: OeviAssets.mascot('idle'),
              title: l10n.boardEmptyTitle,
              message: l10n.boardFilteredEmpty,
              actionLabel: l10n.filterReset,
              actionIcon: Icons.filter_alt_off_rounded,
              onAction: () => _setFilter(DepartureFilter.none),
            ),
          ),
        )
      else ...[
        SliverList.separated(
          itemCount: shown.length,
          separatorBuilder: (_, _) =>
              const Divider(height: 1, indent: OeviSpacing.lg),
          itemBuilder: (context, i) => StaggeredEntrance(
            index: i,
            child: DepartureTile(
              departure: shown[i],
              now: now,
              onDisruptionTap: switch (shown[i].disruptionIds.firstOrNull) {
                final id? when board.disruption(id) != null =>
                  () => _showDisruption(board.disruption(id)!, board, now),
                _ => null,
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(OeviSpacing.lg),
            child: Text(
              l10n.boardUpdatedAt(stamp),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
      ],
    ];
  }
}

/// Filter-Chips für die Verkehrsmittel der Tafel und die Richtungen.
class _ModeFilterBar extends StatelessWidget {
  const new({
    required this.modes,
    required this.filter,
    required this.onChanged,
    this.onDirections,
  });

  final List<TransitMode> modes;
  final DepartureFilter filter;
  final ValueChanged<DepartureFilter> onChanged;

  /// Öffnet die Auswahl der Richtungen (`null` = nur eine Richtung).
  final VoidCallback? onDirections;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        OeviSpacing.lg,
        OeviSpacing.md,
        OeviSpacing.lg,
        OeviSpacing.xs,
      ),
      child: Row(
        children: [
          ChoiceChip(
            label: Text(l10n.filterAll),
            selected: !filter.isActive,
            onSelected: (_) => onChanged(DepartureFilter.none),
          ),
          if (onDirections case final open?) ...[
            const SizedBox(width: OeviSpacing.sm),
            FilterChip(
              avatar: const Icon(Icons.alt_route_rounded, size: 18),
              showCheckmark: false,
              label: Text(
                filter.directions.isEmpty
                    ? l10n.filterDirections
                    : l10n.filterDirectionsCount(filter.directions.length),
              ),
              selected: filter.directions.isNotEmpty,
              onSelected: (_) => open(),
            ),
          ],
          for (final mode in modes) ...[
            const SizedBox(width: OeviSpacing.sm),
            FilterChip(
              avatar: TransitPictogram(mode, size: 20),
              showCheckmark: false,
              label: Text(modeLabel(l10n, mode)),
              selected: filter.modes.contains(mode),
              onSelected: (_) => onChanged(filter.toggleMode(mode)),
            ),
          ],
        ],
      ),
    );
  }
}
