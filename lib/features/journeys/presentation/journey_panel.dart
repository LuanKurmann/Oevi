import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/empty_state.dart';
import 'package:oevi/design_system/widgets/staggered_entrance.dart';
import 'package:oevi/features/departures/presentation/status_views.dart';
import 'package:oevi/features/journeys/application/journey_providers.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/features/journeys/presentation/journey_card.dart';
import 'package:oevi/features/journeys/presentation/journey_detail_screen.dart';
import 'package:oevi/features/journeys/presentation/journey_time_sheet.dart';
import 'package:oevi/features/journeys/presentation/journey_visuals.dart';
import 'package:oevi/features/journeys/presentation/place_picker.dart';
import 'package:oevi/features/nearby/application/nearby_controller.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Verbindungssuche im Tab „Suchen“: Von, Nach, Zeit und Ergebnisse.
class JourneyPanel extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(journeyFormProvider);
    final query = form.query;
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: _Form()),
        if (query == null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _Idle(same: form.from != null && form.from == form.to),
          )
        else
          _Results(query: query),
      ],
    );
  }
}

class _Form extends ConsumerWidget {
  const new();

  Future<void> _pick(BuildContext context, WidgetRef ref, bool from) async {
    final l10n = AppLocalizations.of(context);
    final place = await showPlacePicker(
      context,
      title: from ? l10n.journeyPickFrom : l10n.journeyPickTo,
    );
    if (place == null) return;
    final c = ref.read(journeyFormProvider.notifier);
    from ? c.setFrom(place) : c.setTo(place);
  }

  Future<void> _time(BuildContext context, WidgetRef ref) async {
    final picked = await showJourneyTimeSheet(
      context,
      current: ref.read(journeyFormProvider).time,
      now: ref.read(clockProvider)(),
    );
    if (picked != null) ref.read(journeyFormProvider.notifier).setTime(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(journeyFormProvider);
    final now = ref.watch(clockProvider)();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: OeviSpacing.lg),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: OeviSpacing.xs),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _PlaceField(
                          label: l10n.journeyFrom,
                          hint: l10n.journeyPickFrom,
                          place: form.from,
                          icon: Icons.trip_origin_rounded,
                          onTap: () => unawaited(_pick(context, ref, true)),
                        ),
                        const Divider(height: 1, indent: 56),
                        _PlaceField(
                          label: l10n.journeyTo,
                          hint: l10n.journeyPickTo,
                          place: form.to,
                          icon: Icons.place_rounded,
                          onTap: () => unawaited(_pick(context, ref, false)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.journeySwap,
                    onPressed: form.from == null && form.to == null
                        ? null
                        : ref.read(journeyFormProvider.notifier).swap,
                    icon: const Icon(Icons.swap_vert_rounded),
                  ),
                  const SizedBox(width: OeviSpacing.xs),
                ],
              ),
              const Divider(height: 1),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OeviSpacing.sm,
                  ),
                  child: TextButton.icon(
                    onPressed: () => unawaited(_time(context, ref)),
                    icon: const Icon(Icons.schedule_rounded),
                    label: Text(journeyTimeLabel(context, form.time, now)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceField extends StatelessWidget {
  const new({
    required this.label,
    required this.hint,
    required this.place,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String hint;
  final JourneyPlace? place;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final value = place == null ? null : placeLabel(l10n, place!);
    return ListTile(
      leading: Icon(
        place is HerePlace ? Icons.my_location_rounded : icon,
        color: scheme.primary,
      ),
      title: Text(label, style: Theme.of(context).textTheme.labelMedium),
      subtitle: Text(
        value ?? hint,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: value == null ? scheme.onSurfaceVariant : null),
      ),
      onTap: onTap,
    );
  }
}

class _Idle extends StatelessWidget {
  const new({required this.same});

  final bool same;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: EmptyState(
        illustration: OeviAssets.mascot(same ? 'worried' : 'happy'),
        title: l10n.journeyIdleTitle,
        message: same ? l10n.journeySame : l10n.journeyIdleMessage,
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const new({required this.query});

  final JourneyQuery query;

  void _open(BuildContext context, Journey j, JourneyResults r) {
    final destination = placeLabel(AppLocalizations.of(context), query.to);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => JourneyDetailScreen(
          journey: j,
          destination: destination,
          disruptions: r.disruptions,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final outcome = ref.watch(journeysProvider(query));
    Widget fill(Widget child) =>
        SliverFillRemaining(hasScrollBody: false, child: Center(child: child));
    return switch (outcome) {
      AsyncData(value: JourneysFound(:final results))
          when results.journeys.isEmpty =>
        fill(
          EmptyState(
            illustration: OeviAssets.mascot('worried'),
            title: l10n.journeyNoneTitle,
            message: l10n.journeyNoneMessage,
          ),
        ),
      AsyncData(value: JourneysFound(:final results)) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          OeviSpacing.lg,
          OeviSpacing.md,
          OeviSpacing.lg,
          OeviSpacing.xxl,
        ),
        sliver: SliverList.list(
          children: [
            for (final (i, j) in results.journeys.indexed)
              StaggeredEntrance(
                index: i,
                child: JourneyCard(
                  journey: j,
                  onTap: () => _open(context, j, results),
                ),
              ),
            if (!query.time.arriveBy)
              Center(
                child: TextButton.icon(
                  onPressed: () => ref
                      .read(journeyFormProvider.notifier)
                      .setTime(
                        JourneyTime.departAt(
                          results.journeys.last.plannedDeparture.add(
                            const Duration(minutes: 1),
                          ),
                        ),
                      ),
                  icon: const Icon(Icons.expand_more_rounded),
                  label: Text(l10n.journeyLater),
                ),
              ),
          ],
        ),
      ),
      AsyncData(value: JourneysFailed(:final failure)) => fill(
        SingleChildScrollView(
          child: FailureView(
            failure: failure,
            onRetry: () => ref.invalidate(journeysProvider(query)),
          ),
        ),
      ),
      AsyncData(value: JourneyNeedsLocation(:final problem)) => fill(
        SingleChildScrollView(
          child: EmptyState(
            illustration: OeviAssets.mascot('worried'),
            title: l10n.journeyLocationTitle,
            message: l10n.journeyLocationMessage,
            actionLabel: l10n.nearbyOpenSettings,
            actionIcon: Icons.settings_rounded,
            onAction: () => unawaited(
              ref.read(locationSourceProvider).openSettings(problem),
            ),
          ),
        ),
      ),
      AsyncError() => fill(
        FailureView(
          failure: .unknown,
          onRetry: () => ref.invalidate(journeysProvider(query)),
        ),
      ),
      _ => fill(LookoutOevi(label: l10n.journeyLoading)),
    };
  }
}
