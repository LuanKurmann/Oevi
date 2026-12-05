import 'dart:io';

import 'package:flutter/services.dart';
import 'package:oevi/features/routines/domain/routine_ports.dart';
import 'package:workmanager/workmanager.dart';

/// Name der Hintergrundaufgabe (auch in `ios/Runner/Info.plist` unter
/// `BGTaskSchedulerPermittedIdentifiers`).
const routineTaskId = 'ch.oevi.routineCheck';

/// Plant die nächste Prüfung mit WorkManager (Android) bzw.
/// BGTaskScheduler (iOS). Beide Systeme garantieren keine exakten Zeiten
/// (Konzept §3.1 D): Övi plant gezielt, das System entscheidet.
class WorkmanagerRoutineScheduler implements RoutineScheduler {
  new({Workmanager? workmanager, bool? isIOS})
    : _workmanager = workmanager ?? Workmanager(),
      _isIOS = isIOS ?? Platform.isIOS;

  final Workmanager _workmanager;
  final bool _isIOS;

  @override
  Future<void> scheduleNext(Duration? delay) async {
    try {
      if (delay == null) {
        await _workmanager.cancelByUniqueName(routineTaskId);
        return;
      }
      final constraints = Constraints(networkType: NetworkType.connected);
      if (_isIOS) {
        // iOS führt einmalige Aufgaben nicht verzögert im Hintergrund aus;
        // App-Refresh mit frühestem Beginn ist der vorgesehene Weg.
        await _workmanager.registerPeriodicTask(
          routineTaskId,
          routineTaskId,
          initialDelay: delay,
          constraints: constraints,
        );
        return;
      }
      await _workmanager.registerOneOffTask(
        routineTaskId,
        routineTaskId,
        initialDelay: delay,
        constraints: constraints,
        existingWorkPolicy: ExistingWorkPolicy.replace,
      );
    } on MissingPluginException {
      // Tests und Plattformen ohne Hintergrundarbeit.
    } on PlatformException {
      // Nicht planbar: „Heute“ zeigt den Status trotzdem.
    }
  }
}
