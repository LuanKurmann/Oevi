import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/design_system/tokens/emoji.dart';

/// Wird von `flutter test` automatisch vor allen Tests ausgeführt.
///
/// Lädt die echten Schriften, damit Golden-Bilder lesbaren Text zeigen statt
/// der Test-Schrift aus Kästchen, und setzt einen leicht toleranten
/// Bildvergleich (Kantenglättung kann je nach Rechner minimal abweichen).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadFonts();
  if (goldenFileComparator is LocalFileComparator) {
    final current = goldenFileComparator as LocalFileComparator;
    goldenFileComparator = TolerantGoldenComparator(
      Uri.parse('${current.basedir}placeholder_test.dart'),
    );
  }
  await testMain();
}

Future<void> _loadFonts() async {
  final families = <String, List<String>>{
    'Nunito': [
      'assets/fonts/Nunito-Bold.ttf',
      'assets/fonts/Nunito-ExtraBold.ttf',
      'assets/fonts/Nunito-Black.ttf',
    ],
    'Inter': [
      'assets/fonts/Inter-Regular.ttf',
      'assets/fonts/Inter-Medium.ttf',
      'assets/fonts/Inter-SemiBold.ttf',
      'assets/fonts/Inter-Bold.ttf',
    ],
  };
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    families['MaterialIcons'] = [
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ];
    // Farbige Emojis für Favoriten-Symbole (liegt dem Flutter-SDK bei).
    families[emojiFontFamily] = [
      '$flutterRoot/engine/src/flutter/txt/third_party/fonts/NotoColorEmoji.ttf',
    ];
  }
  for (final MapEntry(key: family, value: paths) in families.entries) {
    final loader = FontLoader(family);
    for (final path in paths) {
      final file = File(path);
      if (file.existsSync()) {
        loader.addFont(
          Future.syncValue(ByteData.sublistView(file.readAsBytesSync())),
        );
      }
    }
    await loader.load();
  }
}

/// Akzeptiert bis zu 0,5 % abweichende Pixel.
class TolerantGoldenComparator extends LocalFileComparator {
  new(super.testFile);

  static const double maxDiffRate = 0.005;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= maxDiffRate) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
