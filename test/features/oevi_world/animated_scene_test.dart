import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/oevi_world/domain/drive_path.dart';
import 'package:oevi/features/oevi_world/domain/scene.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/features/oevi_world/presentation/animated_scene.dart';
import 'package:oevi/features/oevi_world/presentation/scene_painters.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_app.dart';

final Finder _tram = find.byKey(const Key('driving-oevi'));

const _day = SceneState(phase: DayPhase.day, season: Season.summer);
const _night = SceneState(phase: DayPhase.night, season: Season.winter);

Future<void> _pump(
  WidgetTester tester, {
  SceneState scene = _day,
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
            child: AnimatedScene(scene: scene, semanticLabel: 'Övi-Welt'),
          ),
        ),
      ),
    ),
  );
}

double _x(WidgetTester tester) => tester.getTopLeft(_tram).dx;

Future<void> _wait(WidgetTester tester, double seconds) async {
  // In kleinen Schritten, damit die Ticker-Zeit sauber mitläuft.
  final steps = (seconds * 10).ceil();
  for (var i = 0; i < steps; i++) {
    await tester.pump(Duration(milliseconds: (seconds * 1000 / steps).round()));
  }
}

void main() {
  testWidgets('startet am Halt, fährt ab und kommt wieder', (tester) async {
    await _pump(tester);
    expect(_x(tester), OeviDrive.stopX);

    await _wait(tester, OeviDrive.dwell / 2 + 1);
    expect(_x(tester), greaterThan(OeviDrive.stopX));

    // Gesamt: eine Sekunde vor der nächsten Ankunft.
    await _wait(tester, OeviDrive.cycle - OeviDrive.dwell - 2);
    expect(_x(tester), lessThan(OeviDrive.stopX), reason: 'fährt wieder ein');

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Antippen am Halt lässt Övi sofort abfahren', (tester) async {
    await _pump(tester);
    await tester.pump();
    await tester.tap(_tram);
    await _wait(tester, 0.6);
    expect(_x(tester), greaterThan(OeviDrive.stopX));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('nachts schläft Övi am Halt, die Szene lebt weiter', (
    tester,
  ) async {
    await _pump(tester, scene: _night);
    await _wait(tester, 3);
    await tester.tap(_tram);
    await _wait(tester, 2);
    expect(_x(tester), OeviDrive.stopX);
    expect(tester.hasRunningAnimations, isTrue, reason: 'Schnee, Sterne');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('bei „Bewegung reduzieren“ steht alles still', (tester) async {
    disableAnimations(tester);
    await _pump(tester);
    await tester.pump(const Duration(seconds: 5));
    expect(_x(tester), OeviDrive.stopX);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.tap(_tram);
    await tester.pump(const Duration(seconds: 1));
    expect(_x(tester), OeviDrive.stopX);
  });

  testWidgets('fährt in der gewählten Akzentfarbe, Szene beschriftet', (
    tester,
  ) async {
    disableAnimations(tester);
    await _pump(tester, prefs: {'settings.accent': 'lavendel'});
    final names = tester
        .widgetList<SvgPicture>(find.byType(SvgPicture))
        .map((w) => (w.bytesLoader as SvgAssetLoader).assetName);
    expect(names, contains(endsWith('oevi_side_happy_lavendel.svg')));
    expect(names, contains(endsWith('day_summer_land.svg')));
    expect(find.bySemanticsLabel('Övi-Welt'), findsOneWidget);
  });

  for (final phase in DayPhase.values) {
    for (final season in Season.values) {
      testWidgets('zeichnet ${phase.name}/${season.name} ohne Fehler', (
        tester,
      ) async {
        await _pump(
          tester,
          scene: SceneState(phase: phase, season: season),
        );
        await _wait(tester, 2.5);
        expect(find.byType(CustomPaint), findsWidgets);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  for (final weather in WeatherCondition.values) {
    for (final phase in [DayPhase.day, DayPhase.night]) {
      testWidgets('zeichnet Wetter ${weather.name} (${phase.name})', (
        tester,
      ) async {
        await _pump(
          tester,
          scene: SceneState(
            phase: phase,
            season: Season.summer,
            weather: weather,
          ),
        );
        // Über einen Blitz hinweg (alle 7 s, erster bei 1,5 s nach Start).
        await _wait(tester, 2.5);
        await tester.pump(const Duration(milliseconds: 20));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('bei Regen schaut Övi besorgt und hat Licht an', (tester) async {
    disableAnimations(tester);
    await _pump(tester, scene: _day.withWeather(WeatherCondition.rain));
    final names = tester
        .widgetList<SvgPicture>(find.byType(SvgPicture))
        .map((w) => (w.bytesLoader as SvgAssetLoader).assetName);
    expect(
      names,
      contains(endsWith('oevi_side_worried_${OeviAccent.fallback.id}.svg')),
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is HeadlightPainter,
      ),
      findsOneWidget,
    );
  });

  test('Painter zeichnen neu bei anderer Szene', () {
    final clock = ValueNotifier<double>(0);
    final a = SkyPainter(clock: clock, scene: _day);
    expect(a.shouldRepaint(SkyPainter(clock: clock, scene: _day)), isFalse);
    expect(a.shouldRepaint(SkyPainter(clock: clock, scene: _night)), isTrue);
    expect(
      const WheelsPainter(angle: 1)
          .shouldRepaint(const WheelsPainter(angle: 2)),
      isTrue,
    );
    expect(const SparkPainter().shouldRepaint(const SparkPainter()), isFalse);
    expect(
      const HeadlightPainter().shouldRepaint(const HeadlightPainter()),
      isFalse,
    );
  });
}
