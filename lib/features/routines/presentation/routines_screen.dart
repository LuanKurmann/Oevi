import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/emoji.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/empty_state.dart';
import 'package:oevi/design_system/widgets/staggered_entrance.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/routines/application/routines_controller.dart';
import 'package:oevi/features/routines/domain/routine.dart';
import 'package:oevi/features/routines/presentation/routine_editor.dart';
import 'package:oevi/features/routines/presentation/routine_visuals.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Alle Pendel-Routinen („Mehr → Pendel-Routinen“).
class RoutinesScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final favorites = ref.read(favoritesProvider);
    if (favorites.isEmpty) {
      context.go(Routes.search);
      return;
    }
    final picked = await showModalBottomSheet<Favorite>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => _StopPicker(favorites: favorites),
    );
    if (picked == null || !context.mounted) return;
    await showRoutineEditor(context, newRoutineDraft(ref, picked), isNew: true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final routines = ref.watch(routinesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreRoutines)),
      floatingActionButton: routines.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => unawaited(_create(context, ref)),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.routineNew),
            ),
      body: routines.isEmpty
          ? Center(
              child: SingleChildScrollView(
                child: EmptyState(
                  illustration: OeviAssets.mascot('sleeping'),
                  title: l10n.routinesEmptyTitle,
                  message: l10n.routinesEmptyMessage,
                  actionLabel: l10n.routineNew,
                  actionIcon: Icons.add_rounded,
                  onAction: () => unawaited(_create(context, ref)),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                OeviSpacing.lg,
                OeviSpacing.md,
                OeviSpacing.lg,
                96,
              ),
              children: [
                const _QuietHoursCard(),
                const SizedBox(height: OeviSpacing.md),
                for (final (i, r) in routines.indexed)
                  StaggeredEntrance(
                    index: i,
                    child: RoutineTile(routine: r),
                  ),
              ],
            ),
    );
  }
}

/// Eine Routine in der Liste: antippen zum Bearbeiten.
class RoutineTile extends ConsumerWidget {
  const new({required this.routine, super.key});

  final Routine routine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = ref.read(clockProvider)();
    // Nur der Zwischenspeicher: die Liste löst keine Abfragen aus.
    final board = ref.read(departureRepositoryProvider).peek(routine.stop.id);
    final paused = routine.isPausedOn(now);
    final emoji = routine.emoji;
    final summary = [
      routineSummary(l10n, routine, locale),
      filterSummary(l10n, routine.filter, board),
      if (paused) l10n.routinePausedToday,
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: OeviSpacing.md),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: OeviSpacing.lg,
          vertical: OeviSpacing.sm,
        ),
        leading: SizedBox(
          width: 40,
          child: Center(
            child: emoji != null
                ? ExcludeSemantics(child: Text(emoji, style: emojiStyle(26)))
                : routine.stop.modes.isNotEmpty
                ? TransitPictogram(routine.stop.modes.first, size: 36)
                : const Icon(Icons.event_repeat_rounded),
          ),
        ),
        title: Text(routine.title),
        subtitle: Text(summary.join('\n')),
        isThreeLine: true,
        trailing: Icon(
          routine.notify
              ? Icons.notifications_active_rounded
              : Icons.notifications_off_outlined,
          semanticLabel: routine.notify ? l10n.routineNotify : null,
        ),
        onTap: () => unawaited(showRoutineEditor(context, routine)),
      ),
    );
  }
}

/// Auswahl der Haltestelle für eine neue Routine: Favoriten oder Suche.
class _StopPicker extends StatelessWidget {
  const new({required this.favorites});

  final List<Favorite> favorites;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: OeviSpacing.lg),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            OeviSpacing.xl,
            0,
            OeviSpacing.xl,
            OeviSpacing.sm,
          ),
          child: Semantics(
            header: true,
            child: Text(
              l10n.routinePickStop,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        for (final f in favorites)
          ListTile(
            leading: SizedBox(
              width: 40,
              child: Center(
                child: f.emoji != null
                    ? ExcludeSemantics(
                        child: Text(f.emoji!, style: emojiStyle(24)),
                      )
                    : f.stop.modes.isNotEmpty
                    ? TransitPictogram(f.stop.modes.first, size: 32)
                    : const Icon(Icons.place_rounded),
              ),
            ),
            title: Text(f.title),
            subtitle: f.hasCustomLabel ? Text(f.stop.name) : null,
            onTap: () => Navigator.of(context).pop(f),
          ),
        ListTile(
          leading: const SizedBox(width: 40, child: Icon(Icons.search_rounded)),
          title: Text(l10n.routineSearchStop),
          onTap: () {
            Navigator.of(context).pop();
            context.go(Routes.search);
          },
        ),
      ],
    );
  }
}

/// Ruhezeit für alle Routinen: an/aus und Zeiten.
class _QuietHoursCard extends ConsumerWidget {
  const new();

  Future<int?> _pick(BuildContext context, int minute) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(quietHoursProvider.notifier);
    final quiet = ref.read(quietHoursProvider);
    final start = await _pick(context, quiet.startMinute);
    if (start == null || !context.mounted) return;
    final end = await _pick(context, quiet.endMinute);
    if (end == null) return;
    await controller.set(
      quiet.copyWith(enabled: true, startMinute: start, endMinute: end),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final quiet = ref.watch(quietHoursProvider);
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.bedtime_rounded),
            title: Text(l10n.routineQuietTitle),
            subtitle: Text(
              quiet.enabled
                  ? l10n.routineQuietSubtitle(
                      minuteLabel(quiet.startMinute),
                      minuteLabel(quiet.endMinute),
                    )
                  : l10n.routineQuietOff,
            ),
            value: quiet.enabled,
            onChanged: (on) => unawaited(
              ref
                  .read(quietHoursProvider.notifier)
                  .set(quiet.copyWith(enabled: on)),
            ),
          ),
          if (quiet.enabled)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.only(
                  right: OeviSpacing.sm,
                  bottom: OeviSpacing.xs,
                ),
                child: TextButton(
                  onPressed: () => unawaited(_change(context, ref)),
                  child: Text(l10n.routineQuietChange),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
