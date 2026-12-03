import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/features/nearby/data/platform_location_source.dart';
import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const source = PlatformLocationSource();
  final calls = <String>[];

  void answer(Object? Function(MethodCall call) handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(PlatformLocationSource.channel, (call) async {
          calls.add(call.method);
          return handler(call);
        });
  }

  setUp(calls.clear);
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(PlatformLocationSource.channel, null),
  );

  test('Erlaubnis lesen und anfragen', () async {
    answer((call) => call.method == 'permissionStatus' ? 'denied' : 'granted');
    expect(await source.permission(), LocationPermission.denied);
    expect(await source.requestPermission(), LocationPermission.granted);
    expect(calls, ['permissionStatus', 'requestPermission']);
  });

  test('Fehler des Kanals → noch nie gefragt', () async {
    answer((_) => throw PlatformException(code: 'busy'));
    expect(await source.requestPermission(), LocationPermission.notDetermined);
  });

  test(
    'ohne Plattform (kein Kanal) → noch nie gefragt bzw. nicht verfügbar',
    () async {
      expect(await source.permission(), LocationPermission.notDetermined);
      await expectLater(
        source.currentPosition(),
        throwsA(
          isA<LocationException>().having(
            (e) => e.problem,
            'problem',
            LocationProblem.unavailable,
          ),
        ),
      );
      await source.openSettings(LocationProblem.permissionDeniedForever);
    },
  );

  test('Position', () async {
    answer(
      (call) => switch (call.method) {
        'isServiceEnabled' => true,
        _ => {'latitude': 47.3, 'longitude': 8, 'accuracy': 35.0},
      },
    );
    expect(await source.currentPosition(), const GeoPoint(47.3, 8));
    expect(calls, ['isServiceEnabled', 'currentPosition']);
  });

  Future<void> expectProblem(LocationProblem problem) => expectLater(
    source.currentPosition(),
    throwsA(
      isA<LocationException>().having((e) => e.problem, 'problem', problem),
    ),
  );

  test('Standortdienste aus', () async {
    answer((_) => false);
    await expectProblem(LocationProblem.serviceDisabled);
  });

  test('unbrauchbare Antwort', () async {
    answer((call) => call.method == 'isServiceEnabled' ? true : {'lat': 1});
    await expectProblem(LocationProblem.unavailable);
  });

  for (final (code, problem) in [
    ('permission', LocationProblem.permissionDenied),
    ('service', LocationProblem.serviceDisabled),
    ('timeout', LocationProblem.timeout),
    ('unavailable', LocationProblem.unavailable),
    ('anders', LocationProblem.unavailable),
  ]) {
    test('Plattformfehler $code → ${problem.name}', () async {
      answer(
        (call) => call.method == 'isServiceEnabled'
            ? true
            : throw PlatformException(code: code),
      );
      await expectProblem(problem);
    });
  }

  test('Einstellungen: Standortdienste oder App', () async {
    answer((_) => true);
    await source.openSettings(LocationProblem.serviceDisabled);
    await source.openSettings(LocationProblem.permissionDeniedForever);
    expect(calls, ['openLocationSettings', 'openAppSettings']);
    answer((_) => throw PlatformException(code: 'nope'));
    await source.openSettings(LocationProblem.timeout);
  });
}
