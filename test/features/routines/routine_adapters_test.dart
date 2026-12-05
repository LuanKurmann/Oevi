import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/features/routines/data/local_routine_notifications.dart';
import 'package:oevi/features/routines/data/workmanager_routine_scheduler.dart';
import 'package:workmanager/workmanager.dart';

class _Android extends Fake implements AndroidFlutterLocalNotificationsPlugin {
  new(this.result);
  final Object? result;
  @override
  Future<bool?> requestNotificationsPermission() async {
    if (result is Exception) throw result! as Exception;
    return result as bool?;
  }
}

class _IOS extends Fake implements IOSFlutterLocalNotificationsPlugin {
  @override
  Future<bool?> requestPermissions({
    bool sound = false,
    bool alert = false,
    bool badge = false,
    bool provisional = false,
    bool critical = false,
    bool carPlay = false,
    bool providesAppNotificationSettings = false,
  }) async => alert && sound;
}

class _Plugin extends Fake implements FlutterLocalNotificationsPlugin {
  Exception? initError;
  Exception? showError;
  Object? android = true;
  NotificationAppLaunchDetails? launch;
  DidReceiveNotificationResponseCallback? onResponse;
  int inits = 0;
  final shown = <(int, String?, String?, String?)>[];

  @override
  Future<bool?> initialize({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async {
    inits++;
    if (initError != null) throw initError!;
    expect(settings.android!.defaultIcon, '@drawable/ic_stat_oevi');
    onResponse = onDidReceiveNotificationResponse;
    return true;
  }

  @override
  Future<void> show({
    required int id,
    String? title,
    String? body,
    NotificationDetails? notificationDetails,
    String? payload,
  }) async {
    if (showError != null) throw showError!;
    expect(notificationDetails!.android!.channelId, 'routines');
    expect(notificationDetails.android!.channelName, 'Pendel-Routinen');
    shown.add((id, title, body, payload));
  }

  @override
  Future<NotificationAppLaunchDetails?>
  getNotificationAppLaunchDetails() async {
    if (launch == null) throw PlatformException(code: 'x');
    return launch;
  }

  @override
  T? resolvePlatformSpecificImplementation<
    T extends FlutterLocalNotificationsPlatform
  >() {
    if (T == AndroidFlutterLocalNotificationsPlugin) {
      return _Android(android) as T;
    }
    if (T == IOSFlutterLocalNotificationsPlugin) {
      return _IOS() as T;
    }
    return null;
  }
}

class _Workmanager extends Fake implements Workmanager {
  Exception? error;
  final calls = <String>[];

  @override
  Future<void> registerOneOffTask(
    String uniqueName,
    String taskName, {
    Map<String, dynamic>? inputData,
    Duration? initialDelay,
    Constraints? constraints,
    ExistingWorkPolicy? existingWorkPolicy,
    BackoffPolicy? backoffPolicy,
    Duration? backoffPolicyDelay,
    String? tag,
    OutOfQuotaPolicy? outOfQuotaPolicy,
    ForegroundServiceConfig? foregroundServiceConfig,
    bool expedited = false,
  }) async {
    if (error != null) throw error!;
    expect(constraints!.networkType, NetworkType.connected);
    expect(existingWorkPolicy, ExistingWorkPolicy.replace);
    calls.add('oneOff $uniqueName ${initialDelay!.inMinutes}');
  }

  @override
  Future<void> registerPeriodicTask(
    String uniqueName,
    String taskName, {
    Duration? frequency,
    Duration? flexInterval,
    Map<String, dynamic>? inputData,
    Duration? initialDelay,
    Constraints? constraints,
    ExistingPeriodicWorkPolicy? existingWorkPolicy,
    BackoffPolicy? backoffPolicy,
    Duration? backoffPolicyDelay,
    String? tag,
    ForegroundServiceConfig? foregroundServiceConfig,
  }) async => calls.add('periodic $uniqueName ${initialDelay!.inMinutes}');

  @override
  Future<void> cancelByUniqueName(String uniqueName) async =>
      calls.add('cancel $uniqueName');
}

void main() {
  group('Mitteilungen', () {
    late _Plugin plugin;
    LocalRoutineNotifications notifications({
      bool android = true,
      bool ios = false,
    }) => LocalRoutineNotifications(
      channelName: 'Pendel-Routinen',
      channelDescription: 'Ausfälle …',
      plugin: plugin,
      isAndroid: android,
      isIOS: ios,
    );

    setUp(() => plugin = _Plugin());

    test(
      'zeigen, einmal einrichten, Antippen meldet die Haltestelle',
      () async {
        final n = notifications();
        final taps = <String>[];
        n.taps.listen(taps.add);
        await n.show(id: 1, title: 'T', body: 'B', payload: 'stop');
        await n.show(id: 2, title: 'T', body: 'B');
        expect(plugin.inits, 1);
        expect(plugin.shown.first, (1, 'T', 'B', 'stop'));
        plugin.onResponse!(
          const NotificationResponse(
            notificationResponseType:
                NotificationResponseType.selectedNotification,
            payload: 'stop',
          ),
        );
        plugin.onResponse!(
          const NotificationResponse(
            notificationResponseType:
                NotificationResponseType.selectedNotification,
            payload: '',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(taps, ['stop']);
      },
    );

    test('Erlaubnis je Plattform', () async {
      expect(await notifications().requestPermission(), isTrue);
      plugin.android = false;
      expect(await notifications().requestPermission(), isFalse);
      plugin.android = null;
      expect(await notifications().requestPermission(), isFalse);
      plugin.android = PlatformException(code: 'x');
      expect(await notifications().requestPermission(), isFalse);
      expect(
        await notifications(android: false, ios: true).requestPermission(),
        isTrue,
      );
      expect(await notifications(android: false).requestPermission(), isFalse);
    });

    test('Start über eine Mitteilung', () async {
      final n = notifications();
      expect(await n.launchStopId(), isNull); // PlatformException
      plugin.launch = const NotificationAppLaunchDetails(false);
      expect(await n.launchStopId(), isNull);
      plugin.launch = const NotificationAppLaunchDetails(
        true,
        notificationResponse: NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          payload: 'hb',
        ),
      );
      expect(await n.launchStopId(), 'hb');
      plugin.launch = const NotificationAppLaunchDetails(
        true,
        notificationResponse: NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
        ),
      );
      expect(await n.launchStopId(), isNull);
    });

    test('ohne Plugin oder bei Fehlern still', () async {
      plugin.initError = MissingPluginException();
      final missing = notifications();
      await missing.show(id: 1, title: 'T', body: 'B');
      expect(await missing.requestPermission(), isFalse);
      expect(await missing.launchStopId(), isNull);
      expect(plugin.shown, isEmpty);
      plugin
        ..initError = PlatformException(code: 'x')
        ..inits = 0;
      await notifications().show(id: 1, title: 'T', body: 'B');
      plugin
        ..initError = null
        ..showError = PlatformException(code: 'x');
      await notifications().show(id: 1, title: 'T', body: 'B');
      expect(plugin.shown, isEmpty);
    });
  });

  group('Planung', () {
    test(
      'Android einmalig, iOS App-Refresh, keine Routine → abbrechen',
      () async {
        final wm = _Workmanager();
        await WorkmanagerRoutineScheduler(
          workmanager: wm,
          isIOS: false,
        ).scheduleNext(const Duration(minutes: 5));
        await WorkmanagerRoutineScheduler(
          workmanager: wm,
          isIOS: true,
        ).scheduleNext(const Duration(minutes: 45));
        await WorkmanagerRoutineScheduler(
          workmanager: wm,
          isIOS: false,
        ).scheduleNext(null);
        expect(wm.calls, [
          'oneOff $routineTaskId 5',
          'periodic $routineTaskId 45',
          'cancel $routineTaskId',
        ]);
      },
    );

    test('Fehler der Plattform werden geschluckt', () async {
      final wm = _Workmanager()..error = MissingPluginException();
      final scheduler = WorkmanagerRoutineScheduler(
        workmanager: wm,
        isIOS: false,
      );
      await scheduler.scheduleNext(const Duration(minutes: 5));
      wm.error = PlatformException(code: 'x');
      await scheduler.scheduleNext(const Duration(minutes: 5));
      expect(wm.calls, isEmpty);
    });
  });
}
