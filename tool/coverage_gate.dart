// Prüft lcov-Abdeckung gegen Mindestwerte.
//
// Aufruf: dart run tool/coverage_gate.dart <lcov.info> <min%> [<prefix>=<min%> ...]
// Beispiel: dart run tool/coverage_gate.dart coverage/lcov.info 85 lib/core/=95
//
// Generierte Dateien (*.g.dart, lib/l10n/generated/) werden ignoriert, ebenso
// Workspace-Pakete (packages/…), die ihr eigenes Gate haben.
import 'dart:io';

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Aufruf: coverage_gate.dart <lcov.info> <min%> [prefix=min%]',
    );
    exit(64);
  }
  final files = <String, (int hit, int total)>{};
  String? current;
  var hit = 0;
  var total = 0;
  for (final line in File(args[0]).readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      current = line.substring(3).replaceAll(r'\', '/');
      hit = total = 0;
    } else if (line.startsWith('DA:')) {
      total++;
      if (!line.endsWith(',0')) hit++;
    } else if (line == 'end_of_record' && current != null) {
      if (!_isGenerated(current)) files[current] = (hit, total);
      current = null;
    }
  }

  final rules = <(String, double)>[
    ('', double.parse(args[1])),
    for (final rule in args.skip(2))
      (rule.split('=').first, double.parse(rule.split('=').last)),
  ];

  var ok = true;
  for (final (prefix, min) in rules) {
    final selected = files.entries.where((e) => e.key.contains(prefix));
    final h = selected.fold(0, (s, e) => s + e.value.$1);
    final t = selected.fold(0, (s, e) => s + e.value.$2);
    final pct = t == 0 ? 100.0 : h * 100 / t;
    final pass = pct >= min;
    ok &= pass;
    stdout.writeln(
      '${pass ? '✓' : '✗'} ${prefix.isEmpty ? 'gesamt' : prefix}: '
      '${pct.toStringAsFixed(1)} % ($h/$t), Minimum $min %',
    );
  }
  if (!ok) {
    stdout.writeln('\nDateien unter 80 %:');
    for (final MapEntry(key: f, value: (h, t)) in files.entries) {
      if (t > 0 && h * 100 / t < 80) stdout.writeln('  $f: $h/$t');
    }
    exit(1);
  }
}

bool _isGenerated(String path) =>
    path.endsWith('.g.dart') ||
    path.contains('/l10n/generated/') ||
    path.startsWith('packages/');
