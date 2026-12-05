import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/routines/application/routines_controller.dart';
import 'package:oevi/features/routines/domain/quiet_hours.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  DateTime at(int h, int m) => DateTime(2026, 12, 4, h, m);

  test('über Mitternacht und am Tag', () {
    const night = QuietHours();
    expect(night.contains(at(23, 0)), isTrue);
    expect(night.contains(at(5, 59)), isTrue);
    expect(night.contains(at(6, 0)), isFalse);
    expect(night.contains(at(21, 59)), isFalse);
    const day = QuietHours(startMinute: 12 * 60, endMinute: 13 * 60);
    expect(day.contains(at(12, 30)), isTrue);
    expect(day.contains(at(13, 0)), isFalse);
    expect(night.copyWith(enabled: false).contains(at(23, 0)), isFalse);
    expect(
      const QuietHours(startMinute: 60, endMinute: 60).contains(at(1, 0)),
      isFalse,
    );
  });

  test('JSON, Unsinn ergibt den Standard, Gleichheit', () {
    const q = QuietHours(enabled: false, startMinute: 1, endMinute: 2);
    expect(QuietHours.fromJson(q.toJson()), q);
    expect(QuietHours.fromJson(q.toJson()).hashCode, q.hashCode);
    expect(QuietHours.fromJson('x'), const QuietHours());
    expect(
      QuietHours.fromJson(const {'start': -5, 'end': 9999}),
      const QuietHours(),
    );
    expect(q == q.copyWith(startMinute: 3), isFalse);
  });

  test('Speicher: Standard, merken, kaputt', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer make() {
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      return c;
    }

    final c = make();
    expect(c.read(quietHoursProvider), const QuietHours());
    await c
        .read(quietHoursProvider.notifier)
        .set(const QuietHours(startMinute: 23 * 60, endMinute: 7 * 60));
    expect(make().read(quietHoursProvider).startMinute, 23 * 60);
    await prefs.setString(QuietHoursController.key, '{kaputt');
    expect(make().read(quietHoursProvider), const QuietHours());
  });
}
