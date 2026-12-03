import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/empty_state.dart';
import 'package:oevi/design_system/widgets/staggered_entrance.dart';
import 'package:oevi/features/departures/presentation/status_views.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/nearby/application/nearby_controller.dart';
import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/nearby/domain/nearby_state.dart';
import 'package:oevi/features/nearby/domain/nearby_stop.dart';
import 'package:oevi/features/nearby/presentation/radar_view.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// „In der Nähe“: Haltestellen rund um den eigenen Standort (Konzept
/// §3.1 A). Der Standort wird nur mit Einwilligung und nur in dieser
/// Ansicht abgefragt.
class NearbyScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(nearbyProvider);
    final controller = ref.read(nearbyProvider.notifier);
    final demo = ref.watch(isDemoModeProvider);

    void open(Stop stop) =>
        unawaited(context.push(Routes.searchStop(stop), extra: stop));

    final body = switch (state) {
      NearbyChecking() ||
      NearbyLocating() => _Scanning(label: l10n.nearbyLocating),
      NearbyIntro() => _Intro(onAllow: () => unawaited(controller.enable())),
      NearbyLoaded(stops: []) => _Empty(
        onRetry: () => unawaited(controller.refresh()),
      ),
      NearbyLoaded(:final stops, :final radiusMeters, :final approximate) =>
        _Results(
          stops: stops,
          radiusMeters: radiusMeters,
          approximate: approximate,
          onOpen: open,
        ),
      NearbyLocationProblem(:final problem) => _Problem(
        problem: problem,
        onAskAgain: () => unawaited(controller.enable()),
        onRetry: () => unawaited(controller.refresh()),
        onSettings: () => unawaited(controller.openSettings(problem)),
      ),
      NearbyFailed(:final failure) => Center(
        child: SingleChildScrollView(
          child: FailureView(
            failure: failure,
            onRetry: () => unawaited(controller.refresh()),
          ),
        ),
      ),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.nearbyTitle),
        actions: [
          if (state is NearbyLoaded)
            IconButton(
              tooltip: l10n.refresh,
              onPressed: () => unawaited(controller.refresh()),
              icon: const Icon(Icons.refresh_rounded),
            ),
        ],
      ),
      body: Column(
        children: [
          if (demo)
            Padding(
              padding: const EdgeInsets.only(bottom: OeviSpacing.sm),
              child: InfoBanner(
                icon: Icons.science_outlined,
                message: l10n.demoBanner,
              ),
            ),
          Expanded(
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              child: KeyedSubtree(
                key: ValueKey(state.runtimeType),
                child: body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Formatiert eine Entfernung („120 m“, „1,4 km“).
String distanceLabel(AppLocalizations l10n, double meters) =>
    switch (displayDistance(meters)) {
      (meters: final m?, kilometers: _) => l10n.nearbyDistanceMeters(m),
      (meters: _, kilometers: final km?) => l10n.nearbyDistanceKm(km),
      _ => l10n.nearbyDistanceMeters(meters.round()),
    };

class _Scanning extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(OeviSpacing.xl),
    children: [
      RadarView(semanticsLabel: label, scanning: true),
      const SizedBox(height: OeviSpacing.lg),
      ExcludeSemantics(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      const SizedBox(height: OeviSpacing.md),
      const Center(
        child: SizedBox(width: 140, child: LinearProgressIndicator()),
      ),
    ],
  );
}

class _Intro extends StatelessWidget {
  const new({required this.onAllow});

  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(OeviSpacing.xl),
      children: [
        ExcludeSemantics(child: RadarView(semanticsLabel: l10n.nearbyTitle)),
        const SizedBox(height: OeviSpacing.xl),
        Semantics(
          header: true,
          child: Text(
            l10n.nearbyIntroTitle,
            style: text.headlineMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: OeviSpacing.sm),
        Text(
          l10n.nearbyIntroMessage,
          style: text.bodyLarge?.copyWith(color: text.bodySmall?.color),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: OeviSpacing.xl),
        Center(
          child: FilledButton.icon(
            onPressed: onAllow,
            icon: const Icon(Icons.my_location_rounded),
            label: Text(l10n.nearbyIntroAllow),
          ),
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const new({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        child: EmptyState(
          illustration: OeviAssets.mascot('worried'),
          title: l10n.nearbyEmptyTitle,
          message: l10n.nearbyEmptyMessage,
          actionLabel: l10n.retry,
          actionIcon: Icons.refresh_rounded,
          onAction: onRetry,
        ),
      ),
    );
  }
}

class _Problem extends StatelessWidget {
  const new({
    required this.problem,
    required this.onAskAgain,
    required this.onRetry,
    required this.onSettings,
  });

  final LocationProblem problem;
  final VoidCallback onAskAgain;
  final VoidCallback onRetry;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, message, action, onAction, icon) = switch (problem) {
      LocationProblem.permissionDenied => (
        l10n.nearbyDeniedTitle,
        l10n.nearbyDeniedMessage,
        l10n.nearbyAskAgain,
        onAskAgain,
        Icons.my_location_rounded,
      ),
      LocationProblem.permissionDeniedForever => (
        l10n.nearbyDeniedTitle,
        l10n.nearbyDeniedForeverMessage,
        l10n.nearbyOpenSettings,
        onSettings,
        Icons.settings_rounded,
      ),
      LocationProblem.serviceDisabled => (
        l10n.nearbyServiceOffTitle,
        l10n.nearbyServiceOffMessage,
        l10n.nearbyOpenSettings,
        onSettings,
        Icons.settings_rounded,
      ),
      LocationProblem.timeout || LocationProblem.unavailable => (
        l10n.nearbyUnavailableTitle,
        l10n.nearbyUnavailableMessage,
        l10n.retry,
        onRetry,
        Icons.refresh_rounded,
      ),
    };
    final settings = onAction == onSettings;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            EmptyState(
              illustration: OeviAssets.mascot(
                problem == LocationProblem.permissionDenied ||
                        problem == LocationProblem.permissionDeniedForever
                    ? 'sad'
                    : 'worried',
              ),
              title: title,
              message: message,
              actionLabel: action,
              actionIcon: icon,
              onAction: onAction,
            ),
            // Nach dem Umweg über die Einstellungen nochmals prüfen.
            if (settings)
              TextButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const new({
    required this.stops,
    required this.radiusMeters,
    required this.approximate,
    required this.onOpen,
  });

  final List<NearbyStop> stops;
  final int radiusMeters;
  final bool approximate;
  final ValueChanged<Stop> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: OeviSpacing.xl),
      children: [
        if (approximate)
          InfoBanner(
            icon: Icons.blur_on_rounded,
            message: l10n.nearbyApproximate,
            warning: true,
          ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OeviSpacing.xl,
            vertical: OeviSpacing.md,
          ),
          child: RadarView(
            semanticsLabel: l10n.nearbyRadarSemantics(stops.length),
            stops: stops,
            rangeMeters: radiusMeters.toDouble(),
            onStopTap: onOpen,
          ),
        ),
        for (final (i, s) in stops.indexed)
          StaggeredEntrance(
            index: i,
            child: _NearbyTile(nearby: s, onTap: () => onOpen(s.stop)),
          ),
      ],
    );
  }
}

/// Ein Treffer: Piktogramm, Name, Verkehrsmittel, Gehzeit und Entfernung.
class _NearbyTile extends StatelessWidget {
  const new({required this.nearby, required this.onTap});

  final NearbyStop nearby;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final stop = nearby.stop;
    final distance = distanceLabel(l10n, nearby.distanceMeters);
    final walk = l10n.nearbyWalk(nearby.walkingMinutes);
    final modes = stop.modes.map((m) => modeLabel(l10n, m)).join(' · ');
    return Semantics(
      button: true,
      label: l10n.nearbyStopSemantics(stop.name, distance, walk),
      excludeSemantics: true,
      onTap: onTap,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: OeviSpacing.lg),
        leading: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: stop.modes.isEmpty
                ? CircleAvatar(
                    backgroundColor: scheme.secondaryContainer,
                    child: const Icon(Icons.place_rounded),
                  )
                : TransitPictogram(stop.modes.first, size: 40),
          ),
        ),
        title: Text(stop.name),
        subtitle: Text([if (modes.isNotEmpty) modes, walk].join('\n')),
        isThreeLine: modes.isNotEmpty,
        trailing: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: OeviSpacing.sm,
            vertical: OeviSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(OeviRadius.pill),
          ),
          child: Text(
            distance,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
