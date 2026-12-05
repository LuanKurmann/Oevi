import 'dart:async';

import 'package:oevi/features/routines/domain/routine_ports.dart';

/// Merkt sich Benachrichtigungen statt sie zu zeigen.
class FakeRoutineNotifications
    implements RoutineNotifications, NotificationTaps {
  new({this.allowed = true, this.launch});

  bool allowed;
  final String? launch;
  int permissionRequests = 0;
  final shown = <({int id, String title, String body, String? payload})>[];
  final _taps = StreamController<String>.broadcast();

  /// Simuliert das Antippen einer Benachrichtigung.
  void tap(String stopId) => _taps.add(stopId);

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> launchStopId() async => launch;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allowed;
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async => shown.add((id: id, title: title, body: body, payload: payload));
}

/// Merkt sich die geplanten Prüfungen.
class FakeRoutineScheduler implements RoutineScheduler {
  final scheduled = <Duration?>[];

  @override
  Future<void> scheduleNext(Duration? delay) async => scheduled.add(delay);
}
