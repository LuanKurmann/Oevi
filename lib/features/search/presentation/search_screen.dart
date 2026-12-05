import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/empty_state.dart';
import 'package:oevi/design_system/widgets/staggered_entrance.dart';
import 'package:oevi/features/departures/presentation/status_views.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/favorites/presentation/favorite_toggle.dart';
import 'package:oevi/features/journeys/presentation/journey_panel.dart';
import 'package:oevi/features/nearby/presentation/nearby_entry.dart';
import 'package:oevi/features/stops/application/stop_providers.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Haltestellensuche mit Verlauf. Gesucht wird erst, wenn kurz nicht mehr
/// getippt wird – das schont das Kontingent der Fahrplan-API.
class SearchScreen extends ConsumerStatefulWidget {
  const new({super.key});

  /// Wartezeit nach dem letzten Tastendruck.
  static const Duration debounce = Duration(milliseconds: 300);

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  bool _journey = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(SearchScreen.debounce, () {
      if (mounted) setState(() => _query = value.trim());
    });
    // Für das Löschen-Symbol sofort neu zeichnen.
    setState(() {});
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() => _query = '');
  }

  void _open(Stop stop) {
    unawaited(ref.read(recentStopsProvider.notifier).add(stop));
    FocusScope.of(context).unfocus();
    unawaited(context.push(Routes.searchStop(stop), extra: stop));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final demo = ref.watch(isDemoModeProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSearch)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OeviSpacing.lg,
              OeviSpacing.xs,
              OeviSpacing.lg,
              OeviSpacing.sm,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(l10n.searchModeStops),
                    icon: const Icon(Icons.place_rounded),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(l10n.searchModeJourney),
                    icon: const Icon(Icons.alt_route_rounded),
                  ),
                ],
                selected: {_journey},
                onSelectionChanged: (s) {
                  FocusScope.of(context).unfocus();
                  setState(() => _journey = s.first);
                },
              ),
            ),
          ),
          if (demo)
            Padding(
              padding: const EdgeInsets.only(bottom: OeviSpacing.sm),
              child: InfoBanner(
                icon: Icons.science_outlined,
                message: l10n.demoBanner,
              ),
            ),
          if (_journey)
            const Expanded(child: JourneyPanel())
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OeviSpacing.lg,
                OeviSpacing.xs,
                OeviSpacing.lg,
                OeviSpacing.sm,
              ),
              child: TextField(
                controller: _controller,
                onChanged: _onChanged,
                onSubmitted: (v) {
                  _debounce?.cancel();
                  setState(() => _query = v.trim());
                },
                textInputAction: TextInputAction.search,
                autocorrect: false,
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.searchClear,
                          onPressed: _clear,
                          icon: const Icon(Icons.close_rounded),
                        ),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(OeviRadius.pill),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: _query.isEmpty ? _recent(context) : _results(context),
            ),
          ],
        ],
      ),
    );
  }

  Widget _recent(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final recent = ref.watch(recentStopsProvider);
    final nearby = NearbyEntry(
      onTap: () {
        FocusScope.of(context).unfocus();
        unawaited(context.push(Routes.nearby));
      },
    );
    if (recent.isEmpty) {
      return ListView(
        children: [
          nearby,
          EmptyState(
            illustration: OeviAssets.mascot('happy'),
            title: l10n.searchIdleTitle,
            message: l10n.searchIdleMessage,
          ),
        ],
      );
    }
    return ListView(
      children: [
        nearby,
        Padding(
          padding: const EdgeInsets.fromLTRB(
            OeviSpacing.lg,
            OeviSpacing.md,
            OeviSpacing.sm,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.searchRecentTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              TextButton(
                onPressed: () =>
                    unawaited(ref.read(recentStopsProvider.notifier).clear()),
                child: Text(l10n.searchRecentClear),
              ),
            ],
          ),
        ),
        for (final (i, stop) in recent.indexed)
          StaggeredEntrance(
            index: i,
            child: _StopTile(
              stop: stop,
              leadingIcon: Icons.history_rounded,
              onTap: () => _open(stop),
            ),
          ),
      ],
    );
  }

  Widget _results(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final results = ref.watch(stopSearchProvider(_query));
    return switch (results) {
      AsyncData(value: Ok(value: final stops)) when stops.isEmpty => Center(
        child: SingleChildScrollView(
          child: EmptyState(
            illustration: OeviAssets.mascot('worried'),
            title: l10n.searchNoResultsTitle,
            message: l10n.searchNoResultsMessage(_query),
          ),
        ),
      ),
      AsyncData(value: Ok(value: final stops)) => ListView.builder(
        // Neue Suche → Treffer gleiten neu herein.
        key: ValueKey(_query),
        itemCount: stops.length,
        itemBuilder: (context, i) => StaggeredEntrance(
          index: i,
          child: _StopTile(stop: stops[i], onTap: () => _open(stops[i])),
        ),
      ),
      AsyncData(value: Err(:final failure)) => Center(
        child: SingleChildScrollView(
          child: FailureView(
            failure: failure,
            onRetry: () => ref.invalidate(stopSearchProvider(_query)),
          ),
        ),
      ),
      _ => Center(child: LookoutOevi(label: l10n.searchLoading)),
    };
  }
}

/// Ein Treffer: Piktogramm, Name, Verkehrsmittel, Favoriten-Stern.
class _StopTile extends StatelessWidget {
  const new({required this.stop, required this.onTap, this.leadingIcon});

  final Stop stop;
  final VoidCallback onTap;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final modes = stop.modes;
    final Widget leading = leadingIcon != null || modes.isEmpty
        ? CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            child: Icon(leadingIcon ?? Icons.place_rounded),
          )
        : TransitPictogram(modes.first, size: 40);
    return ListTile(
      contentPadding: const EdgeInsets.only(
        left: OeviSpacing.lg,
        right: OeviSpacing.xs,
      ),
      leading: SizedBox(width: 40, height: 40, child: Center(child: leading)),
      title: Text(stop.name),
      subtitle: modes.isEmpty
          ? null
          : Text(modes.map((m) => modeLabel(l10n, m)).join(' · ')),
      trailing: FavoriteToggle(stop: stop),
      onTap: onTap,
    );
  }
}
