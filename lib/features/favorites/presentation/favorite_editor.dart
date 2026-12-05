import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/tokens/emoji.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/departures/presentation/direction_sheet.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/routines/presentation/routine_visuals.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Dialog für eigenen Namen, Symbol und Richtungen. Liefert den geänderten
/// Favoriten oder `null` bei „Abbrechen“. [board] ist die zuletzt geladene
/// Tafel: aus ihr kommen die wählbaren Linien und Richtungen.
Future<Favorite?> showFavoriteEditor(
  BuildContext context,
  Favorite favorite, {
  DepartureBoard? board,
}) => showDialog<Favorite>(
  context: context,
  builder: (_) => _FavoriteEditor(favorite: favorite, board: board),
);

class _FavoriteEditor extends StatefulWidget {
  const new({required this.favorite, this.board});
  final Favorite favorite;
  final DepartureBoard? board;

  @override
  State<_FavoriteEditor> createState() => _FavoriteEditorState();
}

class _FavoriteEditorState extends State<_FavoriteEditor> {
  late final _name = TextEditingController(text: widget.favorite.label ?? '');
  late String? _emoji = widget.favorite.emoji;
  late DepartureFilter _filter = widget.favorite.filter;

  Future<void> _pickDirections() => showDirectionSheet(
    context,
    directions: directionsOf(widget.board?.departures ?? const []),
    filter: _filter,
    onChanged: (f) => setState(() => _filter = f),
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final label = _name.text.trim();
    Navigator.of(context).pop(
      widget.favorite.copyWith(
        label: label,
        clearLabel: label.isEmpty,
        emoji: _emoji,
        clearEmoji: _emoji == null,
        filter: _filter,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.favoriteEditTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 30,
              decoration: InputDecoration(
                labelText: l10n.favoriteNameLabel,
                hintText: widget.favorite.stop.name,
              ),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: OeviSpacing.sm),
            Text(
              l10n.favoriteIconLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: OeviSpacing.sm),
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
            const SizedBox(height: OeviSpacing.md),
            Text(
              l10n.routineDirections,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: OeviSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.alt_route_rounded),
                const SizedBox(width: OeviSpacing.md),
                Expanded(
                  child: Text(
                    filterSummary(l10n, _filter, widget.board, separator: '\n'),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: OeviSpacing.xs,
              children: [
                TextButton(
                  onPressed: widget.board == null && _filter.directions.isEmpty
                      ? null
                      : () => unawaited(_pickDirections()),
                  child: Text(l10n.routineChange),
                ),
                if (_filter.isActive)
                  TextButton(
                    onPressed: () =>
                        setState(() => _filter = DepartureFilter.none),
                    child: Text(l10n.filterReset),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
