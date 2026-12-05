import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Auswahl der Richtungen („17 Richtung Bern Bahnhof“). Jede Änderung geht
/// sofort an [onChanged], damit sich die Tafel dahinter gleich anpasst.
Future<void> showDirectionSheet(
  BuildContext context, {
  required List<LineDirection> directions,
  required DepartureFilter filter,
  required ValueChanged<DepartureFilter> onChanged,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) => DirectionSheet(
    directions: directions,
    initial: filter,
    onChanged: onChanged,
  ),
);

class DirectionSheet extends StatefulWidget {
  const new({
    required this.directions,
    required this.initial,
    required this.onChanged,
    super.key,
  });

  /// Richtungen, die auf der Tafel gerade vorkommen.
  final List<LineDirection> directions;
  final DepartureFilter initial;
  final ValueChanged<DepartureFilter> onChanged;

  @override
  State<DirectionSheet> createState() => _DirectionSheetState();
}

class _DirectionSheetState extends State<DirectionSheet> {
  late DepartureFilter _filter = widget.initial;

  void _set(DepartureFilter next) {
    setState(() => _filter = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final present = {for (final d in widget.directions) d.key};
    // Gewählt, aber gerade ohne Abfahrt (z. B. spätabends): trotzdem zeigen,
    // damit man die Auswahl wieder aufheben kann.
    final missing = [
      for (final key in _filter.directions.toList()..sort())
        if (!present.contains(key)) key,
    ];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.35,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Expanded(
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.only(bottom: OeviSpacing.md),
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
                      l10n.directionSheetTitle,
                      style: text.titleLarge,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    OeviSpacing.xl,
                    0,
                    OeviSpacing.xl,
                    OeviSpacing.md,
                  ),
                  child: Text(
                    l10n.directionSheetHint,
                    style: text.bodyMedium?.copyWith(
                      color: text.bodySmall?.color,
                    ),
                  ),
                ),
                for (final key in missing) _missingTile(l10n, key),
                for (final d in widget.directions) _tile(l10n, d),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: OeviSpacing.lg,
              vertical: OeviSpacing.sm,
            ),
            child: Row(
              children: [
                TextButton(
                  onPressed: _filter.directions.isEmpty
                      ? null
                      : () => _set(_filter.withoutDirections()),
                  child: Text(l10n.directionAll),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.directionDone),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(AppLocalizations l10n, LineDirection d) {
    final main = d.destinations.firstOrNull ?? '';
    final others = d.destinations.skip(1).take(3).toList();
    return Semantics(
      label: l10n.directionSemantics(d.line, main),
      child: CheckboxListTile(
        value: _filter.directions.contains(d.key),
        onChanged: (_) => _set(_filter.toggleDirection(d.key)),
        secondary: LineBadge(line: d.line, mode: d.mode),
        title: ExcludeSemantics(child: Text(l10n.directionTo(main))),
        subtitle: others.isEmpty
            ? null
            : Text(l10n.directionAlso(others.join(', '))),
        contentPadding: const EdgeInsets.symmetric(horizontal: OeviSpacing.lg),
      ),
    );
  }

  Widget _missingTile(AppLocalizations l10n, String key) {
    final (line, destination) = _parseKey(key);
    return CheckboxListTile(
      value: true,
      onChanged: (_) => _set(_filter.toggleDirection(key)),
      secondary: LineBadge(line: line, mode: TransitMode.other),
      title: Text(destination == null ? line : l10n.directionTo(destination)),
      subtitle: Text(l10n.directionNotNow),
      contentPadding: const EdgeInsets.symmetric(horizontal: OeviSpacing.lg),
    );
  }

  /// `17|R` → („17“, null), `17|>Bern` → („17“, „Bern“).
  static (String, String?) _parseKey(String key) {
    final i = key.indexOf('|');
    if (i < 0) return (key, null);
    final rest = key.substring(i + 1);
    return (
      key.substring(0, i),
      rest.startsWith('>') ? rest.substring(1) : null,
    );
  }
}
