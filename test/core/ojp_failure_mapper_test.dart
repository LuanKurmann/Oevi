import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/network/ojp_failure_mapper.dart';
import 'package:oevi/core/result.dart';
import 'package:ojp_client/ojp_client.dart';

void main() {
  group('failureFromOjp', () {
    for (final MapEntry(key: exception, value: failure)
        in <OjpException, Failure>{
          const OjpNetworkException('x'): Failure.offline,
          const OjpRateLimitException('x'): Failure.rateLimited,
          const OjpAuthException('x'): Failure.unauthorized,
          const OjpHttpException('x', statusCode: 503):
              Failure.serviceUnavailable,
          const OjpHttpException('x', statusCode: 404): Failure.invalidData,
          const OjpParseException('x'): Failure.invalidData,
          const OjpServiceException('x'): Failure.invalidData,
        }.entries) {
      test('$exception → ${failure.name}', () {
        expect(failureFromOjp(exception), failure);
      });
    }
  });

  group('guardOjp', () {
    test('verpackt Erfolg', () async {
      expect(await guardOjp(() async => 42), const Result<int>.ok(42));
    });

    test('übersetzt OjpException', () async {
      final result = await guardOjp<int>(
        () async => throw const OjpNetworkException('weg'),
      );
      expect(result, const Result<int>.err(Failure.offline));
    });

    test('lässt Programmierfehler durch', () {
      expect(
        guardOjp<int>(() async => throw StateError('bug')),
        throwsStateError,
      );
    });
  });
}
