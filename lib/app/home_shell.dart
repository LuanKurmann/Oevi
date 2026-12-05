import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/disruptions/application/disruption_providers.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/home_widgets/application/widget_sync.dart';
import 'package:oevi/features/routines/application/routine_providers.dart';
import 'package:oevi/features/routines/application/routines_controller.dart';
import 'package:oevi/features/routines/domain/routine_ports.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Grundgerüst mit Tab-Leiste.
class HomeShell extends ConsumerStatefulWidget {
  const new({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<String>? _taps;

  @override
  void initState() {
    super.initState();
    // Pendel-Routinen: nächste Hintergrundprüfung planen und angetippte
    // Benachrichtigungen zur Tafel führen.
    unawaited(ref.read(routineRescheduleProvider)());
    final notifications = ref.read(routineNotificationsProvider);
    if (notifications is NotificationTaps) {
      final taps = notifications as NotificationTaps;
      _taps = taps.taps.listen(_openStop);
      unawaited(
        taps.launchStopId().then((id) {
          if (id != null) _openStop(id);
        }),
      );
    }
    // Verlässt man die App, bekommen die Homescreen-Widgets den neusten
    // Stand.
    _lifecycle = AppLifecycleListener(
      onHide: () => unawaited(ref.read(widgetSyncProvider.notifier).flush()),
    );
  }

  void _openStop(String stopId) {
    if (!mounted) return;
    GoRouter.of(context).go(
      Uri(path: '${Routes.today}/haltestelle/${Uri.encodeComponent(stopId)}')
          .toString(),
    );
  }

  @override
  void dispose() {
    unawaited(_taps?.cancel());
    _lifecycle.dispose();
    super.dispose();
  }

  StatefulNavigationShell get navigationShell => widget.navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Zahl der laufenden Störungen an Lieblingshaltestellen.
    final active = ref.watch(activeDisruptionCountProvider);
    // Övi merkt sich laufende Störungen und erkennt, wann sie behoben sind.
    // Andere Favoriten → Widgets sofort neu.
    ref
      ..listen(favoritesProvider, (_, _) {
        unawaited(ref.read(widgetSyncProvider.notifier).flush(force: true));
      })
      // Andere App-Sprache → Widgets sofort in der neuen Sprache.
      ..listen(contentLanguageProvider, (_, _) {
        unawaited(ref.read(widgetSyncProvider.notifier).flush(force: true));
      })
      // Routinen geändert → Hintergrundprüfung neu planen.
      ..listen(routinesProvider, (_, _) {
        unawaited(ref.read(routineRescheduleProvider)());
        unawaited(ref.read(widgetSyncProvider.notifier).flush(force: true));
      });
    ref.listen(favoriteDisruptionsProvider, (_, next) {
      if (next case AsyncData(value: Ok(:final value))) {
        unawaited(
          ref.read(resolvedDisruptionsProvider.notifier).observe(value),
        );
      }
    });
    Widget withBadge(Widget icon) => active == 0
        ? icon
        : Semantics(
            label: l10n.disruptionsBadge(active),
            child: Badge(label: Text('$active'), child: icon),
          );
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          unawaited(HapticFeedback.selectionClick());
          navigationShell.goBranch(
            index,
            // Erneutes Antippen des aktiven Tabs springt zu dessen Anfang.
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.navToday,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search_rounded),
            label: l10n.navSearch,
          ),
          NavigationDestination(
            icon: withBadge(const Icon(Icons.warning_amber_rounded)),
            selectedIcon: withBadge(const Icon(Icons.warning_rounded)),
            label: l10n.navDisruptions,
          ),
          NavigationDestination(
            icon: const Icon(Icons.more_horiz_rounded),
            label: l10n.navMore,
          ),
        ],
      ),
    );
  }
}
