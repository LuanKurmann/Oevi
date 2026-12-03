@Tags(['screenshot'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/design_system/theme/oevi_theme.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/oevi_world/domain/drive_path.dart';
import 'package:oevi/features/oevi_world/presentation/scene_header.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Rendert einen ganzen Fahrzyklus von Övi als Einzelbilder nach
/// `build/oevi_drive/`. Daraus macht `tool/make_drive_gif.py` ein GIF.
///
/// `flutter test test/screenshots/drive_animation_test.dart --run-skipped --update-goldens`
void main() {
  const fps = 12;

  testWidgets('Övi fährt – Einzelbilder', (tester) async {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(390, 300) * 2;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const boundary = Key('scene');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => DateTime(2026, 7, 14, 10)),
        ],
        child: MaterialApp(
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
            child: RepaintBoundary(key: boundary, child: SceneHeader()),
          ),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump();

    final frames = OeviDrive.cycle.inMilliseconds * fps ~/ 1000;
    const step = Duration(milliseconds: 1000 ~/ fps);
    for (var i = 0; i < frames; i++) {
      await expectLater(
        find.byKey(boundary),
        matchesGoldenFile(
          '../../build/oevi_drive/frame_${i.toString().padLeft(3, '0')}.png',
        ),
      );
      await tester.pump(step);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
