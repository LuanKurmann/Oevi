import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/oevi_world/domain/drive_path.dart';
import 'package:oevi/features/oevi_world/presentation/driving_oevi.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_app.dart';

final Finder _tram = find.byKey(const Key('driving-oevi'));

Future<void> _pump(
  WidgetTester tester, {
  required bool sleeping,
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sharedPrefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(sharedPrefs)],
      child: MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 390,
            height: 220,
            child: DrivingOevi(sleeping: sleeping),
          ),
        ),
      ),
    ),
  );
}

double _x(WidgetTester tester) => tester.getTopLeft(_tram).dx;

void main() {
  testWidgets('startet am Halt und fährt danach ab', (tester) async {
    await _pump(tester, sleeping: false);
    expect(_x(tester), OeviDrive.stopX);

    // Haltezeit verstreicht, dann fährt Övi nach rechts.
    await tester.pump(OeviDrive.cycle * 0.35);
    expect(_x(tester), greaterThan(OeviDrive.stopX));

    // Später kommt Övi von links wieder.
    await tester.pump(OeviDrive.cycle * 0.5);
    expect(_x(tester), lessThan(OeviDrive.stopX));

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Antippen am Halt lässt Övi sofort abfahren', (tester) async {
    await _pump(tester, sleeping: false);
    await tester.tap(_tram);
    await tester.pump(); // erster Frame startet die Fahrt
    await tester.pump(OeviDrive.cycle * 0.1);
    expect(_x(tester), greaterThan(OeviDrive.stopX));

    // Während der Fahrt ändert Antippen nichts.
    final before = _x(tester);
    await tester.tap(_tram, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 16));
    expect(_x(tester), greaterThanOrEqualTo(before));

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('nachts schläft Övi und steht still', (tester) async {
    await _pump(tester, sleeping: true);
    await tester.pump(OeviDrive.cycle);
    expect(_x(tester), OeviDrive.stopX);
    await tester.tap(_tram);
    await tester.pump(OeviDrive.cycle * 0.2);
    expect(_x(tester), OeviDrive.stopX);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('bei „Bewegung reduzieren“ steht Övi still', (tester) async {
    disableAnimations(tester);
    await _pump(tester, sleeping: false);
    await tester.pump(OeviDrive.cycle * 0.5);
    expect(_x(tester), OeviDrive.stopX);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('fährt in der gewählten Akzentfarbe', (tester) async {
    disableAnimations(tester);
    await _pump(
      tester,
      sleeping: false,
      prefs: {'settings.accent': 'lavendel'},
    );
    final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(
      (svg.bytesLoader as SvgAssetLoader).assetName,
      endsWith('oevi_side_happy_lavendel.svg'),
    );
  });
}
