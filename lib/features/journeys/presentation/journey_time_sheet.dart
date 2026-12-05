import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Wählt Abfahrt oder Ankunft, Tag und Uhrzeit.
Future<JourneyTime?> showJourneyTimeSheet(
  BuildContext context, {
  required JourneyTime current,
  required DateTime now,
}) => showModalBottomSheet<JourneyTime>(
  context: context,
  showDragHandle: true,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (context) => JourneyTimeSheet(current: current, now: now),
);

class JourneyTimeSheet extends StatefulWidget {
  const new({required this.current, required this.now, super.key});

  final JourneyTime current;
  final DateTime now;

  @override
  State<JourneyTimeSheet> createState() => _JourneyTimeSheetState();
}

class _JourneyTimeSheetState extends State<JourneyTimeSheet> {
  late bool _arrive = widget.current.arriveBy;
  late DateTime _at = (widget.current.at ?? widget.now).toLocal();

  DateTime get _today =>
      DateTime(widget.now.year, widget.now.month, widget.now.day);

  int get _dayOffset =>
      DateTime(_at.year, _at.month, _at.day).difference(_today).inDays;

  void _setDay(int offset) {
    final d = _today.add(Duration(days: offset));
    setState(
      () => _at = DateTime(d.year, d.month, d.day, _at.hour, _at.minute),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_at),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _at = DateTime(
        _at.year,
        _at.month,
        _at.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OeviSpacing.xl,
        0,
        OeviSpacing.xl,
        OeviSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.journeyTimeTitle, style: text.titleLarge),
          ),
          const SizedBox(height: OeviSpacing.md),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: false,
                label: Text(l10n.journeyDeparture),
                icon: const Icon(Icons.logout_rounded),
              ),
              ButtonSegment(
                value: true,
                label: Text(l10n.journeyArrival),
                icon: const Icon(Icons.login_rounded),
              ),
            ],
            selected: {_arrive},
            onSelectionChanged: (s) => setState(() => _arrive = s.first),
          ),
          const SizedBox(height: OeviSpacing.md),
          Wrap(
            spacing: OeviSpacing.sm,
            runSpacing: OeviSpacing.sm,
            children: [
              for (final (offset, label) in [
                (0, l10n.journeyToday),
                (1, l10n.journeyTomorrow),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _dayOffset == offset,
                  onSelected: (_) => _setDay(offset),
                ),
            ],
          ),
          const SizedBox(height: OeviSpacing.md),
          OutlinedButton.icon(
            onPressed: _pickTime,
            icon: const Icon(Icons.schedule_rounded),
            label: Text(formatClock(context, _at), style: text.titleLarge),
          ),
          const SizedBox(height: OeviSpacing.lg),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () =>
                      Navigator.of(context).pop(const JourneyTime.now()),
                  child: Text(l10n.journeyNow),
                ),
              ),
              const SizedBox(width: OeviSpacing.sm),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(
                    _arrive
                        ? JourneyTime.arriveAt(_at.toUtc())
                        : JourneyTime.departAt(_at.toUtc()),
                  ),
                  child: Text(l10n.journeyApply),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
