import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Erzwingt die Schichtenregeln der Clean Architecture (siehe
/// docs/KONZEPT.md §5):
///
/// - `domain/` ist reines Dart: kein Flutter, kein Riverpod, kein Speicher,
///   kein Netzwerk und keine anderen Schichten.
///   Ausnahme: die generierten Design-Tokens (Akzentfarbe als Wert).
/// - `data/` kennt keine Oberfläche. Plattformkanäle
///   (`package:flutter/services.dart`) sind erlaubt, sie sind kein UI.
/// - `core/` kennt keine Features.
void main() {
  final importPattern = RegExp(
    r'''^import\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );

  Map<String, List<String>> importsIn(bool Function(String path) where) => {
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File &&
          file.path.endsWith('.dart') &&
          where(file.path.replaceAll(r'\', '/')))
        file.path: [
          for (final m in importPattern.allMatches(file.readAsStringSync()))
            m.group(1)!,
        ],
  };

  void expectNoImports(
    Map<String, List<String>> files,
    bool Function(String import) forbidden,
  ) {
    expect(files, isNotEmpty);
    final violations = [
      for (final MapEntry(key: file, value: imports) in files.entries)
        for (final i in imports.where(forbidden)) '$file → $i',
    ];
    expect(violations, isEmpty);
  }

  test('domain ist reines Dart', () {
    expectNoImports(
      importsIn((p) => p.contains('/domain/')),
      (i) =>
          (i.startsWith('package:flutter') && i != 'package:flutter_test') ||
          i.startsWith('package:material_ui') ||
          i.startsWith('package:shared_preferences') ||
          i.startsWith('package:http') ||
          i.startsWith('package:ojp_client') ||
          i.contains('/data/') ||
          i.contains('/application/') ||
          i.contains('/presentation/') ||
          i.startsWith('package:oevi/app/'),
    );
  });

  test('data kennt keine Oberfläche', () {
    expectNoImports(
      importsIn((p) => p.contains('/data/')),
      (i) =>
          i.startsWith('package:material_ui') ||
          (i.startsWith('package:flutter/') &&
              i != 'package:flutter/services.dart') ||
          i.contains('/presentation/'),
    );
  });

  test('core kennt keine Features', () {
    expectNoImports(
      importsIn((p) => p.contains('lib/core/')),
      (i) =>
          i.startsWith('package:oevi/features/') ||
          i.startsWith('package:oevi/app/'),
    );
  });

  test('keine Tracking-, Analytics- oder Werbe-SDKs', () {
    final pubspec = File('pubspec.yaml').readAsStringSync().toLowerCase();
    const denied = [
      'firebase',
      'crashlytics',
      'sentry',
      'analytics',
      'amplitude',
      'mixpanel',
      'appsflyer',
      'adjust',
      'admob',
      'google_mobile_ads',
      'facebook',
      'datadog',
      'bugsnag',
      'segment',
    ];
    expect(denied.where(pubspec.contains), isEmpty);
  });
}
