import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/design_system/tokens/emoji.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/features/search/presentation/search_screen.dart';
import 'package:oevi/features/stops/application/stop_providers.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Wählt Start oder Ziel: Suche, „Mein Standort“, Favoriten, zuletzt
/// gesucht.
Future<JourneyPlace?> showPlacePicker(
  BuildContext context, {
  required String title,
}) => showModalBottomSheet<JourneyPlace>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => FractionallySizedBox(
    heightFactor: 0.92,
    child: PlacePicker(title: title),
  ),
);

class PlacePicker extends ConsumerStatefulWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  ConsumerState<PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends ConsumerState<PlacePicker> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(SearchScreen.debounce, () {
      if (mounted) setState(() => _query = v.trim());
    });
  }

  void _pick(JourneyPlace place) {
    if (place case JourneyStopPlace(:final stop)) {
      unawaited(ref.read(recentStopsProvider.notifier).add(stop));
    }
    Navigator.of(context).pop(place);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            OeviSpacing.lg,
            0,
            OeviSpacing.lg,
            OeviSpacing.sm,
          ),
          child: Semantics(
            header: true,
            child: Text(
              widget.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: OeviSpacing.lg),
          child: TextField(
            controller: _controller,
            autofocus: true,
            autocorrect: false,
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            onSubmitted: (v) {
              _debounce?.cancel();
              setState(() => _query = v.trim());
            },
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(OeviRadius.pill),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: OeviSpacing.sm),
        Expanded(child: _query.isEmpty ? _suggestions(l10n) : _results()),
      ],
    );
  }

  Widget _suggestions(AppLocalizations l10n) {
    final favorites = ref.watch(favoritesProvider);
    final recent = ref.watch(recentStopsProvider);
    final favoriteIds = {for (final f in favorites) f.stop.id};
    return ListView(
      children: [
        ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: const Icon(Icons.my_location_rounded),
          ),
          title: Text(l10n.journeyHere),
          subtitle: Text(l10n.journeyHereHint),
          onTap: () => _pick(const HerePlace()),
        ),
        if (favorites.isNotEmpty) _header(l10n.journeyFavorites),
        for (final f in favorites)
          ListTile(
            leading: SizedBox(
              width: 40,
              child: Center(
                child: f.emoji != null
                    ? ExcludeSemantics(
                        child: Text(f.emoji!, style: emojiStyle(24)),
                      )
                    : _icon(f.stop),
              ),
            ),
            title: Text(f.title),
            subtitle: f.hasCustomLabel ? Text(f.stop.name) : null,
            onTap: () => _pick(JourneyStopPlace(f.stop)),
          ),
        if (recent.any((s) => !favoriteIds.contains(s.id)))
          _header(l10n.journeyRecent),
        for (final s in recent)
          if (!favoriteIds.contains(s.id))
            ListTile(
              leading: const SizedBox(
                width: 40,
                child: Icon(Icons.history_rounded),
              ),
              title: Text(s.name),
              onTap: () => _pick(JourneyStopPlace(s)),
            ),
      ],
    );
  }

  Widget _results() {
    final results = ref.watch(stopSearchProvider(_query));
    return switch (results) {
      AsyncData(value: Ok(value: final stops)) => ListView(
        children: [
          for (final s in stops)
            ListTile(
              leading: SizedBox(width: 40, child: Center(child: _icon(s))),
              title: Text(s.name),
              onTap: () => _pick(JourneyStopPlace(s)),
            ),
        ],
      ),
      AsyncData(value: Err()) => Center(
        child: IconButton(
          tooltip: AppLocalizations.of(context).retry,
          onPressed: () => ref.invalidate(stopSearchProvider(_query)),
          icon: const Icon(Icons.refresh_rounded),
        ),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }

  Widget _icon(Stop s) => s.modes.isNotEmpty
      ? TransitPictogram(s.modes.first, size: 32)
      : const Icon(Icons.place_rounded);

  Widget _header(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(
      OeviSpacing.lg,
      OeviSpacing.md,
      OeviSpacing.lg,
      OeviSpacing.xs,
    ),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    ),
  );
}
