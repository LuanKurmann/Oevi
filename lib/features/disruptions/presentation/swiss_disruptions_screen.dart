import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/empty_state.dart';
import 'package:oevi/features/departures/presentation/status_views.dart';
import 'package:oevi/features/disruptions/application/disruption_providers.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/disruptions/presentation/disruption_card.dart';
import 'package:oevi/features/disruptions/presentation/disruption_sheet.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Eintrag im Störungs-Tab: „Ganze Schweiz · 16 Meldungen“.
class SwissDisruptionsEntry extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(disruptionFeedProvider) == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final count = switch (ref.watch(swissDisruptionsProvider)) {
      AsyncData(value: Ok(:final value)) when value.available =>
        l10n.disruptionsSwissCount(value.items.length),
      _ => null,
    };
    return Card(
      margin: const EdgeInsets.fromLTRB(
        OeviSpacing.lg,
        OeviSpacing.sm,
        OeviSpacing.lg,
        0,
      ),
      child: ListTile(
        leading: Icon(
          Icons.public_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(l10n.disruptionsSwissTitle),
        subtitle: count == null ? null : Text(count),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const SwissDisruptionsScreen(),
          ),
        ),
      ),
    );
  }
}

/// Alle Meldungen der Schweiz, filterbar nach Linie oder Haltestelle.
class SwissDisruptionsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SwissDisruptionsScreen> createState() =>
      _SwissDisruptionsScreenState();
}

class _SwissDisruptionsScreenState
    extends ConsumerState<SwissDisruptionsScreen> {
  String _filter = '';

  static bool matches(Disruption d, String filter) {
    if (filter.isEmpty) return true;
    final f = filter.toLowerCase();
    return d.title.toLowerCase().contains(f) ||
        d.lines.any((l) => l.toLowerCase() == f) ||
        d.stops.any((s) => s.toLowerCase().contains(f));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.read(clockProvider)();
    final result = ref.watch(swissDisruptionsProvider);
    final body = switch (result) {
      AsyncData(value: Ok(:final value)) when value.available => _list(
        context,
        [
          for (final n in value.items)
            if (matches(n.disruption, _filter)) n.disruption,
        ]..sort((a, b) => compareDisruptions(a, b, now.toUtc())),
        now,
      ),
      AsyncLoading() => Center(
        child: LookoutOevi(label: l10n.disruptionsLoading),
      ),
      _ => Center(
        child: SingleChildScrollView(
          child: EmptyState(
            illustration: OeviAssets.mascot('worried'),
            title: l10n.disruptionsSwissUnavailableTitle,
            message: l10n.disruptionsSwissUnavailableMessage,
            actionLabel: l10n.retry,
            actionIcon: Icons.refresh_rounded,
            onAction: () => ref.invalidate(swissDisruptionsProvider),
          ),
        ),
      ),
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.disruptionsSwissTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OeviSpacing.lg,
              OeviSpacing.xs,
              OeviSpacing.lg,
              OeviSpacing.sm,
            ),
            child: TextField(
              onChanged: (v) => setState(() => _filter = v.trim()),
              autocorrect: false,
              decoration: InputDecoration(
                hintText: l10n.disruptionsSwissFilter,
                prefixIcon: const Icon(Icons.filter_list_rounded),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(OeviRadius.pill),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, List<Disruption> items, DateTime now) {
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(swissDisruptionsProvider);
        await ref.read(swissDisruptionsProvider.future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          OeviSpacing.lg,
          OeviSpacing.xs,
          OeviSpacing.lg,
          OeviSpacing.xxl,
        ),
        children: [
          if (items.isEmpty)
            EmptyState(
              illustration: OeviAssets.noDisruptions,
              title: _filter.isEmpty
                  ? l10n.noDisruptionsTitle
                  : l10n.disruptionsSwissNoMatch,
              message: l10n.noDisruptionsMessage,
            ),
          for (final d in items)
            Padding(
              padding: const EdgeInsets.only(bottom: OeviSpacing.md),
              child: DisruptionCard(
                disruption: d,
                now: now,
                footer: d.stops.isEmpty
                    ? null
                    : l10n.disruptionAffects(d.stops.take(3).join(', ')),
                onTap: () =>
                    unawaited(showDisruptionDetail(context, d, now: now)),
              ),
            ),
          Text(
            l10n.disruptionsSwissSource,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
