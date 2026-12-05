import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/design_system/tokens/emoji.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/departures/application/departure_board_controller.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/departures/presentation/direction_sheet.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/routines/application/routine_providers.dart';
import 'package:oevi/features/routines/application/routines_controller.dart';
import 'package:oevi/features/routines/domain/routine.dart';
import 'package:oevi/features/routines/presentation/routine_visuals.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Öffnet den Editor als Vollbild-Dialog. Speichert selbst und liefert
/// `true`, wenn gespeichert oder gelöscht wurde.
Future<bool> showRoutineEditor(
  BuildContext context,
  Routine routine, {
  bool isNew = false,
}) async =>
    await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => RoutineEditorScreen(routine: routine, isNew: isNew),
      ),
    ) ??
    false;

/// Neue Routine für eine Haltestelle: Mo–Fr, 07:00–07:30, mit [filter].
Routine newRoutineDraft(
  WidgetRef ref,
  Favorite favoriteOrStop, {
  DepartureFilter? filter,
}) => Routine(
  id: ref.read(routinesProvider.notifier).newId(),
  stop: favoriteOrStop.stop,
  emoji: favoriteOrStop.emoji,
  startMinute: 7 * 60,
  endMinute: 7 * 60 + 30,
  filter: filter ?? favoriteOrStop.filter,
);

class RoutineEditorScreen extends ConsumerStatefulWidget {
  const new({required this.routine, super.key, this.isNew = false});

  final Routine routine;
  final bool isNew;

  /// Wählbare Schwellen für Verspätungen (Minuten).
  static const thresholds = [2, 3, 5, 10];

  @override
  ConsumerState<RoutineEditorScreen> createState() =>
      _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends ConsumerState<RoutineEditorScreen> {
  late final _name = TextEditingController(text: widget.routine.name ?? '');
  late String? _emoji = widget.routine.emoji;
  late Set<int> _days = {...widget.routine.weekdays};
  late int _start = widget.routine.startMinute;
  late int _end = widget.routine.endMinute;
  late int _threshold = widget.routine.delayThreshold;
  late bool _notify = widget.routine.notify;
  late DepartureFilter _filter = widget.routine.filter;
  bool _triedSave = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _timeValid => _start < _end;
  bool get _valid => _timeValid && _days.isNotEmpty;

  Future<void> _pickTime({required bool start}) async {
    final current = start ? _start : _end;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    final minute = picked.hour * 60 + picked.minute;
    setState(() {
      if (start) {
        _start = minute;
        // Bequem: Ende mitschieben, wenn es sonst davor läge.
        if (_end <= _start) {
          _end = (_start + 30).clamp(0, Routine.minutesPerDay);
        }
      } else {
        _end = minute == 0 ? Routine.minutesPerDay : minute;
      }
    });
  }

  Future<void> _pickDirections(DepartureFilter filter) async {
    final board = ref.read(departureBoardProvider(widget.routine.stop.id));
    final departures = switch (board) {
      AsyncData(value: Ok(:final value)) => value.departures,
      _ => const <Never>[],
    };
    await showDirectionSheet(
      context,
      directions: directionsOf(departures),
      filter: filter,
      onChanged: (f) => setState(() => _filter = f),
    );
  }

  Future<void> _save() async {
    setState(() => _triedSave = true);
    if (!_valid) {
      unawaited(HapticFeedback.heavyImpact());
      return;
    }
    final name = _name.text.trim();
    final routine = widget.routine.copyWith(
      name: name,
      clearName: name.isEmpty,
      emoji: _emoji,
      clearEmoji: _emoji == null,
      weekdays: _days,
      startMinute: _start,
      endMinute: _end,
      delayThreshold: _threshold,
      notify: _notify,
      filter: _filter,
    );
    await ref.read(routinesProvider.notifier).save(routine);
    unawaited(HapticFeedback.mediumImpact());
    // Erlaubnis erst jetzt erfragen: dann ist klar, wofür (Konzept §3.2).
    final allowed =
        !_notify ||
        await ref.read(routineNotificationsProvider).requestPermission();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.of(context).pop(true);
    messenger?.showSnackBar(
      SnackBar(
        content: Text(allowed ? l10n.routineSaved : l10n.routineNotifyDenied),
      ),
    );
  }

  Future<void> _delete() async {
    final controller = ref.read(routinesProvider.notifier);
    final removed = await controller.remove(widget.routine.id);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.of(context).pop(true);
    if (removed == null) return;
    messenger?.showSnackBar(
      SnackBar(
        content: Text(l10n.routineDeleted),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () =>
              unawaited(controller.restore(removed.$1, removed.$2)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final stop = widget.routine.stop;
    final board = ref.watch(departureBoardProvider(stop.id));
    final loaded = switch (board) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(0, OeviSpacing.lg, 0, OeviSpacing.sm),
      child: Semantics(
        header: true,
        child: Text(title, style: text.titleMedium),
      ),
    );

    Widget error(String message) => Padding(
      padding: const EdgeInsets.only(top: OeviSpacing.xs),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: text.bodySmall?.copyWith(color: scheme.error),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.cancel,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: Text(widget.isNew ? l10n.routineNew : l10n.routineEditTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: OeviSpacing.sm),
            child: FilledButton(onPressed: _save, child: Text(l10n.save)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          OeviSpacing.lg,
          OeviSpacing.md,
          OeviSpacing.lg,
          OeviSpacing.xxl,
        ),
        children: [
          Text(stop.name, style: text.headlineSmall),
          const SizedBox(height: OeviSpacing.md),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 30,
            decoration: InputDecoration(
              labelText: l10n.routineNameLabel,
              hintText: stop.name,
            ),
          ),
          Wrap(
            spacing: OeviSpacing.xs,
            runSpacing: OeviSpacing.xs,
            children: [
              ChoiceChip(
                label: Text(l10n.favoriteNoIcon),
                selected: _emoji == null,
                onSelected: (_) => setState(() => _emoji = null),
              ),
              for (final e in favoriteEmojis)
                ChoiceChip(
                  label: Text(e, style: emojiStyle(18)),
                  selected: _emoji == e,
                  onSelected: (_) => setState(() => _emoji = e),
                ),
            ],
          ),
          section(l10n.routineDays),
          Wrap(
            spacing: OeviSpacing.xs,
            runSpacing: OeviSpacing.xs,
            children: [
              for (var d = DateTime.monday; d <= DateTime.sunday; d++)
                FilterChip(
                  label: Text(weekdayLabel(d, locale)),
                  selected: _days.contains(d),
                  onSelected: (on) => setState(
                    () =>
                        _days = on ? {..._days, d} : (Set.of(_days)..remove(d)),
                  ),
                ),
            ],
          ),
          if (_triedSave && _days.isEmpty) error(l10n.routineDaysEmpty),
          section(l10n.routineTime),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.schedule_rounded),
                  label: Text(l10n.routineFrom(minuteLabel(_start))),
                  onPressed: () => unawaited(_pickTime(start: true)),
                ),
              ),
              const SizedBox(width: OeviSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.schedule_rounded),
                  label: Text(l10n.routineUntil(minuteLabel(_end))),
                  onPressed: () => unawaited(_pickTime(start: false)),
                ),
              ),
            ],
          ),
          if (!_timeValid) error(l10n.routineTimeInvalid),
          section(l10n.routineDirections),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.alt_route_rounded),
              title: Text(
                filterSummary(l10n, _filter, loaded, separator: '\n'),
              ),
              trailing: TextButton(
                onPressed: loaded == null && _filter.directions.isEmpty
                    ? null
                    : () => unawaited(_pickDirections(_filter)),
                child: Text(l10n.routineChange),
              ),
            ),
          ),
          section(l10n.routineNotify),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.routineNotify),
            subtitle: Text(l10n.routineNotifySubtitle),
            value: _notify,
            onChanged: (v) => setState(() => _notify = v),
          ),
          if (_notify) ...[
            Text(l10n.routineDelayThreshold(_threshold), style: text.bodyLarge),
            const SizedBox(height: OeviSpacing.sm),
            Wrap(
              spacing: OeviSpacing.xs,
              children: [
                for (final t in RoutineEditorScreen.thresholds)
                  ChoiceChip(
                    label: Text('$t′'),
                    selected: _threshold == t,
                    onSelected: (_) => setState(() => _threshold = t),
                  ),
              ],
            ),
          ],
          if (!widget.isNew) ...[
            const SizedBox(height: OeviSpacing.xl),
            Center(
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.routineDelete),
                onPressed: () => unawaited(_delete()),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
