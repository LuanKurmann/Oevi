import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:oevi_server/oevi_server.dart';
import 'package:shelf/shelf_io.dart' as io;

/// Startet den Övi-Server. Einstellungen kommen aus Umgebungsvariablen
/// (siehe `server/README.md`). Es gibt bewusst kein Zugriffsprotokoll:
/// keine IP-Adressen, keine Haltestellen, keine Koordinaten im Log.
Future<void> main(List<String> args) async {
  // Gesundheitsprüfung für Docker (`HEALTHCHECK`), ohne curl im Image.
  if (args.contains('--healthcheck')) {
    exitCode = await _healthcheck();
    return;
  }
  final ServerConfig config;
  try {
    config = ServerConfig.fromEnvironment(Platform.environment);
  } on FormatException catch (e) {
    stderr.writeln('Konfiguration ungültig: ${e.message}');
    exitCode = 64;
    return;
  }
  final client = http.Client();
  final app = OeviServer(config: config, client: client)..siriSx.start();
  final server =
      await io.serve(app.handler, InternetAddress.anyIPv4, config.port)
        ..autoCompress = true;
  stdout.writeln(
    'Övi-Server läuft auf Port ${server.port} '
    '(Limits: ${config.upstreamPerMinute}/min, ${config.upstreamPerDay}/Tag; '
    'Monitoring ${config.statsToken.isEmpty ? 'aus' : 'an'}, '
    'Warnungen ${config.alertWebhook == null ? 'aus' : 'an'}, '
    'SIRI-SX ${app.siriSx.configured ? 'an' : 'aus'}).',
  );

  Future<void> stop(ProcessSignal signal) async {
    stdout.writeln('Övi-Server stoppt ($signal).');
    app.siriSx.stop();
    await server.close();
    client.close();
    exit(0);
  }

  ProcessSignal.sigterm.watch().listen(stop);
  ProcessSignal.sigint.watch().listen(stop);
}

Future<int> _healthcheck() async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
  try {
    final request = await client.get('127.0.0.1', port, '/healthz');
    final response = await request.close();
    await response.drain<void>();
    return response.statusCode == 200 ? 0 : 1;
  } on Object {
    return 1;
  } finally {
    client.close(force: true);
  }
}
