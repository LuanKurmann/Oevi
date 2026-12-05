import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/design_system/tokens/emoji.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/live_refresh.dart';
import 'package:oevi/features/departures/application/departure_board_controller.dart';
import 'package:oevi/features/departures/presentation/departure_tile.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/routines/application/routines_controller.dart';
import 'package:oevi/features/routines/domain/routine.dart';
import 'package:oevi/features/routines/domain/routine_check.dart';
import 'package:oevi/features/routines/presentation/routine_editor.dart';
import 'package:oevi/features/routines/presentation/routine_visuals.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Routinen, die gerade dran sind (30 min vor bis Ende des Zeitfensters),
/// als Karten oben auf „Heute“. Ohne laufende Routine: nichts.
class TodayRoutines extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(routinesProvider);
    if (routines.isEmpty) return const SizedBox.shrink();
    // Neu bauen, damit Karten zur richtigen Zeit erscheinen und gehen.
    return LiveRefresh(
      builder: (context) {
        final now = ref.read(clockProvider)();
        final watched = watchedRoutines(routines, now, includePaused: true);
        if (watched.isEmpty) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OeviSpacing.lg,
                OeviSpacing.lg,
                OeviSpacing.lg,
                OeviSpacing.md,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.routinesTodayTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            for (final r in watched) RoutineCard(routine: r, now: now),
          ],
        );
      },
    );
  }
}

/// Statuskarte einer Routine: Ampel, Phase und passende Abfahrten.
class RoutineCard extends ConsumerWidget {
  const new({required this.routine, required this.now, super.key});

  final Routine routine;
  final DateTime now;

  /// So viele Abfahrten zeigt die Karte.
  static const int previewCount = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final paused = routine.isPausedOn(now);
    final board = ref.watch(departureBoardProvider(routine.stop.id));
    final window = routine.windowOn(now);
    final phaseText = now.isBefore(window.start)
        ? l10n.routineSoon(minuteLabel(routine.startMinute))
        : l10n.routineActive(minuteLabel(routine.endMinute));
    final status = switch (board) {
      AsyncData(value: Ok(:final value)) => routineStatus(routine, value, now),
      _ => null,
    };
    final light = paused ? RoutineLight.unknown : status?.light;
    final emoji = routine.emoji;

    return Card(
      margin: const EdgeInsets.fromLTRB(
        OeviSpacing.lg,
        0,
        OeviSpacing.lg,
        OeviSpacing.md,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => unawaited(
          context.push(Routes.todayStop(routine.stop), extra: routine.stop),
        ),
        onLongPress: () => unawaited(showRoutineEditor(context, routine)),
        child: LiveRefresh(
          onRefresh: paused
              ? null
              : () => unawaited(
                  ref
                      .read(departureBoardProvider(routine.stop.id).notifier)
                      .refresh(force: false),
                ),
          builder: (context) => Padding(
            padding: const EdgeInsets.all(OeviSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (emoji != null) ...[
                      ExcludeSemantics(
                        child: Text(emoji, style: emojiStyle(26)),
                      ),
                      const SizedBox(width: OeviSpacing.md),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            routine.title,
                            style: text.titleLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            paused ? l10n.routinePausedToday : phaseText,
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        unawaited(HapticFeedback.selectionClick());
                        unawaited(
                          ref
                              .read(routinesProvider.notifier)
                              .pauseToday(routine.id, paused: !paused),
                        );
                      },
                      child: Text(
                        paused ? l10n.routineResume : l10n.routinePauseToday,
                      ),
                    ),
                  ],
                ),
                if (!paused) ...[
                  const SizedBox(height: OeviSpacing.sm),
                  if (light != null) _Light(light: light),
                  const SizedBox(height: OeviSpacing.xs),
                  switch (board) {
                    AsyncData(value: Ok()) when status != null =>
                      status.departures.isEmpty
                          ? Text(l10n.boardEmptyTitle, style: text.bodyMedium)
                          : Column(
                              children: [
                                for (final d in status.departures.take(
                                  previewCount,
                                ))
                                  DepartureTile(
                                    departure: d,
                                    now: now,
                                    dense: true,
                                  ),
                              ],
                            ),
                    AsyncData(value: Err(:final failure)) => Text(
                      failureTexts(l10n, failure).$1,
                      style: text.bodyMedium?.copyWith(color: scheme.error),
                    ),
                    _ => const Padding(
                      padding: EdgeInsets.symmetric(vertical: OeviSpacing.md),
                      child: LinearProgressIndicator(),
                    ),
                  },
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ampel-Punkt mit Text (Farbe nie allein: der Text sagt dasselbe).
class _Light extends StatelessWidget {
  const new({required this.light});

  final RoutineLight light;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = lightColor(context, light);
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: OeviSpacing.sm),
          Text(
            lightLabel(l10n, light),
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
