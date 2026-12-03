import 'package:meta/meta.dart';
import 'package:oevi/core/failure.dart';

/// Ergebnis einer Operation, die fehlschlagen kann – statt Exceptions über
/// Schichtgrenzen hinweg.
sealed class Result<T> {
  const new();

  /// Erfolg.
  const factory ok(T value) = Ok<T>;

  /// Fehlschlag.
  const factory err(Failure failure) = Err<T>;

  /// Erfolgreich?
  bool get isOk => this is Ok<T>;

  /// Wert oder `null`.
  T? get valueOrNull => switch (this) {
    Ok(:final value) => value,
    Err() => null,
  };

  /// Fehler oder `null`.
  Failure? get failureOrNull => switch (this) {
    Ok() => null,
    Err(:final failure) => failure,
  };

  /// Wandelt den Wert um, Fehler bleiben erhalten.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Ok(:final value) => Result.ok(transform(value)),
    Err(:final failure) => Result.err(failure),
  };

  /// Verarbeitet beide Fälle.
  R fold<R>({
    required R Function(T value) ok,
    required R Function(Failure failure) err,
  }) => switch (this) {
    Ok(:final value) => ok(value),
    Err(:final failure) => err(failure),
  };
}

/// Erfolgreiches Ergebnis.
@immutable
final class Ok<T> extends Result<T> {
  const new(this.value);
  final T value;

  @override
  bool operator ==(Object other) => other is Ok<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// Fehlgeschlagenes Ergebnis.
@immutable
final class Err<T> extends Result<T> {
  const new(this.failure);
  final Failure failure;

  @override
  bool operator ==(Object other) => other is Err<T> && other.failure == failure;

  @override
  int get hashCode => failure.hashCode;
}
