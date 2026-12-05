import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/routines/application/routine_watcher.dart';
import 'package:oevi/features/routines/application/routines_controller.dart';
import 'package:oevi/features/routines/data/local_routine_notifications.dart';
import 'package:oevi/features/routines/data/workmanager_routine_scheduler.dart';
import 'package:oevi/features/routines/domain/routine_ports.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Texte ohne `BuildContext` (auch im Hintergrund), in der App-Sprache.
final appLocalizationsProvider = Provider<AppLocalizations>(
  (ref) => lookupAppLocalizations(Locale(ref.watch(contentLanguageProvider))),
);

/// Lokale Benachrichtigungen (in Tests austauschbar).
final routineNotificationsProvider = Provider<RoutineNotifications>((ref) {
  final l10n = ref.watch(appLocalizationsProvider);
  return LocalRoutineNotifications(
    channelName: l10n.moreRoutines,
    channelDescription: l10n.notificationChannelDescription,
  );
});

/// Planung der Hintergrundprüfung (in Tests austauschbar).
final routineSchedulerProvider = Provider<RoutineScheduler>(
  (ref) => WorkmanagerRoutineScheduler(),
);

/// Plant die nächste Hintergrundprüfung passend zu den Routinen.
final routineRescheduleProvider = Provider<Future<void> Function()>(
  (ref) => () {
    final now = ref.read(clockProvider)();
    return ref
        .read(routineSchedulerProvider)
        .scheduleNext(nextCheckDelay(ref.read(routinesProvider), now));
  },
);

/// Eine Hintergrundprüfung mit den echten Bausteinen (Konzept §5.7).
final routineCheckProvider = Provider<Future<int> Function()>(
  (ref) =>
      () => runRoutineCheck(
        // Frisch aus dem Speicher: im Hintergrund läuft eine eigene Instanz.
        routines: ref.read(routinesRepositoryProvider).load(),
        loadBoard: (stopId) =>
            ref.read(departureRepositoryProvider).load(stopId, force: true),
        sent: ref.read(sentAlertsProvider),
        notifications: ref.read(routineNotificationsProvider),
        scheduler: ref.read(routineSchedulerProvider),
        l10n: ref.read(appLocalizationsProvider),
        now: ref.read(clockProvider)(),
      ),
);
