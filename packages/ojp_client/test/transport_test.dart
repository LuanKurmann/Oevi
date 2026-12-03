import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ojp_client/ojp_client.dart';
import 'package:test/test.dart';

void main() {
  group('HttpOjpTransport', () {
    late http.Request captured;

    HttpOjpTransport transport(
      Future<http.Response> Function(http.Request) handler, {
      String apiKey = 'test-key',
      Duration timeout = const Duration(seconds: 10),
    }) => HttpOjpTransport(
      apiKey: apiKey,
      timeout: timeout,
      client: MockClient((r) {
        captured = r;
        return handler(r);
      }),
    );

    test(
      'sendet POST mit XML, Bearer-Token und neutralem User-Agent',
      () async {
        final t = transport((_) async => http.Response('<OJP/>', 200));
        final body = await t.send('<OJP>Zürich</OJP>');

        expect(body, '<OJP/>');
        expect(captured.method, 'POST');
        expect(captured.url, defaultOjpEndpoint);
        expect(captured.headers['Authorization'], 'Bearer test-key');
        expect(captured.headers['Content-Type'], startsWith('application/xml'));
        expect(captured.headers['Accept'], 'application/xml');
        expect(captured.headers['User-Agent'], 'Oevi-App');
        expect(utf8.decode(captured.bodyBytes), '<OJP>Zürich</OJP>');
      },
    );

    test(
      'ohne API-Key (Proxy) wird kein Authorization-Header gesendet',
      () async {
        final t = transport((_) async => http.Response('ok', 200), apiKey: '');
        await t.send('<OJP/>');
        expect(captured.headers.containsKey('Authorization'), isFalse);
      },
    );

    test('eigener Endpunkt wird verwendet', () async {
      final proxy = Uri.parse('https://proxy.example/ojp');
      final t = HttpOjpTransport(
        apiKey: '',
        endpoint: proxy,
        client: MockClient((r) async {
          captured = r;
          return http.Response('ok', 200);
        }),
      );
      await t.send('<OJP/>');
      expect(captured.url, proxy);
      expect(t.endpoint, proxy);
    });

    test('dekodiert immer UTF-8, auch ohne Zeichensatz im Header', () async {
      final t = transport(
        (_) async => http.Response.bytes(
          utf8.encode('<Text>Zürich, Neuchâtel</Text>'),
          200,
          headers: {'content-type': 'application/xml'},
        ),
      );
      expect(await t.send('<OJP/>'), '<Text>Zürich, Neuchâtel</Text>');
    });

    for (final code in [401, 403]) {
      test('HTTP $code → OjpAuthException', () {
        final t = transport((_) async => http.Response('nein', code));
        expect(t.send('<OJP/>'), throwsA(isA<OjpAuthException>()));
      });
    }

    test('HTTP 429 → OjpRateLimitException mit Retry-After', () {
      final t = transport(
        (_) async =>
            http.Response('zu viel', 429, headers: {'retry-after': '30'}),
      );
      expect(
        t.send('<OJP/>'),
        throwsA(
          isA<OjpRateLimitException>().having(
            (e) => e.retryAfter,
            'retryAfter',
            const Duration(seconds: 30),
          ),
        ),
      );
    });

    test('HTTP 429 ohne Retry-After', () {
      final t = transport((_) async => http.Response('zu viel', 429));
      expect(
        t.send('<OJP/>'),
        throwsA(
          isA<OjpRateLimitException>().having(
            (e) => e.retryAfter,
            'retryAfter',
            isNull,
          ),
        ),
      );
    });

    for (final code in [404, 500, 503]) {
      test('HTTP $code → OjpHttpException', () {
        final t = transport((_) async => http.Response('fehler', code));
        expect(
          t.send('<OJP/>'),
          throwsA(
            isA<OjpHttpException>()
                .having((e) => e.statusCode, 'statusCode', code)
                .having((e) => e.isServerError, 'isServerError', code >= 500),
          ),
        );
      });
    }

    test('Verbindungsfehler → OjpNetworkException', () {
      final t = transport((_) async => throw http.ClientException('offline'));
      expect(
        t.send('<OJP/>'),
        throwsA(
          isA<OjpNetworkException>().having(
            (e) => e.message,
            'message',
            contains('offline'),
          ),
        ),
      );
    });

    test('Zeitüberschreitung → OjpNetworkException', () {
      final t = transport(
        (_) => Completer<http.Response>().future,
        timeout: const Duration(milliseconds: 20),
      );
      expect(t.send('<OJP/>'), throwsA(isA<OjpNetworkException>()));
    });

    test('close schliesst den Client', () {
      final t = transport((_) async => http.Response('ok', 200));
      expect(t.close, returnsNormally);
    });

    test('Standardwerte', () {
      final t = HttpOjpTransport(apiKey: 'k');
      expect(t.endpoint, defaultOjpEndpoint);
      expect(t.timeout, const Duration(seconds: 10));
      expect(t.userAgent, 'Oevi-App');
      t.close();
    });
  });

  group('parseRetryAfter', () {
    test('liest Sekunden', () {
      expect(parseRetryAfter('120'), const Duration(minutes: 2));
      expect(parseRetryAfter(' 0 '), Duration.zero);
    });

    test('ungültig → null', () {
      expect(parseRetryAfter(null), isNull);
      expect(parseRetryAfter(''), isNull);
      expect(parseRetryAfter('-5'), isNull);
      expect(parseRetryAfter('Wed, 21 Oct 2026 07:28:00 GMT'), isNull);
    });
  });
}
