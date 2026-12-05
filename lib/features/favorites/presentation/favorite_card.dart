import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/design_system/theme/oevi_colors.dart';
import 'package:oevi/design_system/tokens/emoji.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/live_refresh.dart';
import 'package:oevi/features/departures/application/departure_board_controller.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/presentation/departure_tile.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/disruptions/presentation/disruption_sheet.dart';
import 'package:oevi/features/disruptions/presentation/disruption_visuals.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/favorites/presentation/favorite_editor.dart';
import 'package:oevi/features/favorites/presentation/favorite_messages.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

enum _Action { edit, up, down, remove }

/// Karte eines Favoriten mit den nächsten drei Abfahrten.
class FavoriteCard extends ConsumerWidget {
  const new({
    required this.favorite,
    required this.index,
    required this.count,
    super.key,
  });

  final Favorite favorite;
  final int index;
  final int count;

  /// So viele Abfahrten zeigt die Karte.
  static const int previewCount = 3;

  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    _Action action,
  ) async {
    final controller = ref.read(favoritesProvider.notifier);
    switch (action) {
      case _Action.edit:
        final edited = await showFavoriteEditor(
          context,
          favorite,
          board: switch (ref.read(departureBoardProvider(favorite.id))) {
            AsyncData(value: Ok(:final value)) => value,
            _ => null,
          },
        );
        if (edited != null) await controller.update(edited);
      case _Action.up:
        await controller.reorder(index, index - 1);
      case _Action.down:
        await controller.reorder(index, index + 1);
      case _Action.remove:
        final removed = await controller.remove(favorite.id);
        if (removed != null && context.mounted) {
          showFavoriteRemoved(context, controller, removed);
        }
    }
  }

  void _open(BuildContext context) => unawaited(
    context.push(Routes.todayStop(favorite.stop), extra: favorite.stop),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = context.oeviColors;
    final board = ref.watch(departureBoardProvider(favorite.id));
    final emoji = favorite.emoji;

    return Card(
      margin: const EdgeInsets.fromLTRB(
        OeviSpacing.lg,
        0,
        OeviSpacing.lg,
        OeviSpacing.md,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: LiveRefresh(
          onRefresh: () => unawaited(
            ref
                .read(departureBoardProvider(favorite.id).notifier)
                .refresh(force: false),
          ),
          builder: (context) {
            final now = ref.read(clockProvider)();
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                OeviSpacing.lg,
                OeviSpacing.md,
                OeviSpacing.xs,
                OeviSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (emoji != null)
                        ExcludeSemantics(
                          child: Text(emoji, style: emojiStyle(26)),
                        )
                      else if (favorite.stop.modes.isNotEmpty)
                        TransitPictogram(favorite.stop.modes.first)
                      else
                        Icon(
                          Icons.place_rounded,
                          color: colors.neutral.inkMuted,
                        ),
                      const SizedBox(width: OeviSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              favorite.title,
                              style: text.titleLarge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (favorite.hasCustomLabel)
                              Text(
                                favorite.stop.name,
                                style: text.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      PopupMenuButton<_Action>(
                        tooltip: l10n.favoriteOptions(favorite.title),
                        onSelected: (a) {
                          unawaited(HapticFeedback.selectionClick());
                          unawaited(_onAction(context, ref, a));
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: _Action.edit,
                            child: Text(l10n.favoriteEdit),
                          ),
                          if (index > 0)
                            PopupMenuItem(
                              value: _Action.up,
                              child: Text(l10n.favoriteMoveUp),
                            ),
                          if (index < count - 1)
                            PopupMenuItem(
                              value: _Action.down,
                              child: Text(l10n.favoriteMoveDown),
                            ),
                          PopupMenuItem(
                            value: _Action.remove,
                            child: Text(l10n.favoriteRemove),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: OeviSpacing.sm),
                  Padding(
                    padding: const EdgeInsets.only(right: OeviSpacing.md),
                    child: switch (board) {
                      AsyncData(value: Ok(value: final b)) => _Preview(
                        departures: favorite.filter
                            .apply(b.upcoming(now).departures)
                            .take(previewCount)
                            .toList(),
                        now: now,
                        stale: b.isStale,
                        stamp: formatClock(context, b.fetchedAt),
                        disruption: b
                            .upcoming(now)
                            .disruptions
                            .where((d) => d.isActiveAt(now.toUtc()))
                            .firstOrNull,
                        lineModes: {
                          for (final d in b.departures) d.line: d.mode,
                        },
                      ),
                      AsyncData(value: Err(:final failure)) => Text(
                        failureTexts(l10n, failure).$1,
                        style: text.bodyMedium?.copyWith(
                          color: colors.status.delayed,
                        ),
                      ),
                      _ => const Padding(
                        padding: EdgeInsets.symmetric(vertical: OeviSpacing.md),
                        child: LinearProgressIndicator(),
                      ),
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const new({
    required this.departures,
    required this.now,
    required this.stale,
    required this.stamp,
    this.disruption,
    this.lineModes = const {},
  });

  final List<Departure> departures;
  final DateTime now;
  final bool stale;
  final String stamp;

  /// Laufende Störung an dieser Haltestelle (die wichtigste).
  final Disruption? disruption;
  final Map<String, TransitMode> lineModes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final disruption = this.disruption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (disruption != null)
          Padding(
            padding: const EdgeInsets.only(bottom: OeviSpacing.xs),
            child: _DisruptionHint(
              disruption: disruption,
              onTap: () => unawaited(
                showDisruptionDetail(
                  context,
                  disruption,
                  now: now,
                  lineModes: lineModes,
                ),
              ),
            ),
          ),
        if (departures.isEmpty)
          Text(l10n.boardEmptyTitle, style: text.bodyMedium)
        else
          for (final d in departures)
            DepartureTile(departure: d, now: now, dense: true),
        if (stale)
          Padding(
            padding: const EdgeInsets.only(top: OeviSpacing.xs),
            child: Row(
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: 16,
                  color: context.oeviColors.status.delayed,
                ),
                const SizedBox(width: OeviSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.boardUpdatedAt(stamp),
                    style: text.bodySmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Kleiner, antippbarer Störungshinweis auf der Favoriten-Karte.
class _DisruptionHint extends StatelessWidget {
  const new({required this.disruption, required this.onTap});

  final Disruption disruption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = context.oeviColors.status;
    final color = disruption.severe ? status.cancelled : status.delayed;
    return Semantics(
      button: true,
      label: '${causeLabel(l10n, disruption.cause)}: ${disruption.title}',
      hint: l10n.disruptionOpenHint,
      excludeSemantics: true,
      child: Material(
        color: disruption.severe
            ? status.cancelledContainer
            : status.delayedContainer,
        borderRadius: BorderRadius.circular(OeviRadius.pill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(OeviRadius.pill),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: OeviSpacing.md),
              child: Row(
                children: [
                  Icon(causeIcon(disruption.cause), size: 18, color: color),
                  const SizedBox(width: OeviSpacing.sm),
                  Expanded(
                    child: Text(
                      disruption.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: color, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 20, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
