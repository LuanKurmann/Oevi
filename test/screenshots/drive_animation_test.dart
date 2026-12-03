@Tags(['screenshot'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/design_system/theme/oevi_theme.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/oevi_world/application/scene_provider.dart';
import 'package:oevi/features/oevi_world/domain/drive_path.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/features/oevi_world/presentation/scene_header.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Rendert die lebendige Övi-Welt (Sommer mit ganzem Fahrzyklus, Winter,
/// Nacht und die Wetter-Varianten) als Einzelbilder nach `build/oevi_drive/<szene>/`. Daraus macht
/// `tool/make_drive_gif.py` GIFs.
///
/// `flutter test test/screenshots/drive_animation_test.dart --run-skipped --update-goldens`
void main() {
  const fps = 12;
  final summer = DateTime(2026, 7, 14, 10);
  final scenes = <(String, DateTime, double, WeatherCondition?)>[
    ('sommer', summer, OeviDrive.cycle, null),
    ('winter', DateTime(2026, 1, 20, 10), 8, null),
    ('nacht', DateTime(2026, 12, 3, 23), 10, null),
    ('bewoelkt', summer, 6, WeatherCondition.cloudy),
    ('nebel', summer, 8, WeatherCondition.fog),
    ('regen', summer, 8, WeatherCondition.rain),
    ('gewitter', summer, 8, WeatherCondition.thunderstorm),
    ('regennacht', DateTime(2026, 9, 3, 23), 6, WeatherCondition.rain),
  ];

  for (final (name, now, seconds, weather) in scenes) {
    testWidgets('Övi-Welt $name – Einzelbilder', (tester) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = const Size(390, 300) * 2;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            clockProvider.overrideWithValue(() => now),
            weatherPreviewProvider.overrideWithBuild((ref, _) => weather),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: OeviTheme.build(
              accent: OeviAccent.fallback,
              brightness: Brightness.light,
            ),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Align(
              alignment: Alignment.topCenter,
              child: SceneHeader(),
            ),
          ),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      await tester.pump();

      final frames = (seconds * fps).round();
      const step = Duration(milliseconds: 1000 ~/ fps);
      for (var i = 0; i < frames; i++) {
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            '../../build/oevi_drive/$name/frame_${i.toString().padLeft(3, '0')}.png',
          ),
        );
        await tester.pump(step);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
