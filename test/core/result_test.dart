import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';

void main() {
  const ok = Result<int>.ok(2);
  const err = Result<int>.err(Failure.offline);

  test('Ok liefert Wert, keinen Fehler', () {
    expect(ok.isOk, isTrue);
    expect(ok.valueOrNull, 2);
    expect(ok.failureOrNull, isNull);
  });

  test('Err liefert Fehler, keinen Wert', () {
    expect(err.isOk, isFalse);
    expect(err.valueOrNull, isNull);
    expect(err.failureOrNull, Failure.offline);
  });

  test('map wandelt nur Erfolge um', () {
    expect(ok.map((v) => v * 10), const Result<int>.ok(20));
    expect(err.map((v) => v * 10), const Result<int>.err(Failure.offline));
  });

  test('fold behandelt beide Fälle', () {
    String describe(Result<int> r) =>
        r.fold(ok: (v) => 'ok $v', err: (f) => 'err ${f.name}');
    expect(describe(ok), 'ok 2');
    expect(describe(err), 'err offline');
  });

  test('Gleichheit und hashCode', () {
    expect(const Ok(1), const Ok(1));
    expect(const Ok(1).hashCode, const Ok(1).hashCode);
    expect(const Ok(1), isNot(const Ok(2)));
    expect(const Err<int>(Failure.unknown), const Err<int>(Failure.unknown));
    expect(const Err<int>(Failure.unknown).hashCode, Failure.unknown.hashCode);
    expect(
      const Err<int>(Failure.unknown),
      isNot(const Err<int>(Failure.offline)),
    );
  });

  test('Failure.isRetryable', () {
    expect(Failure.values.where((f) => f.isRetryable), [
      Failure.offline,
      Failure.rateLimited,
      Failure.serviceUnavailable,
    ]);
  });
}
