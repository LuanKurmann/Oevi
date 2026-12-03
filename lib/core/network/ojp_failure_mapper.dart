import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';
import 'package:ojp_client/ojp_client.dart';

/// Übersetzt Fehler des OJP-Clients in fachliche [Failure]s.
Failure failureFromOjp(OjpException e) => switch (e) {
  OjpNetworkException() => Failure.offline,
  OjpRateLimitException() => Failure.rateLimited,
  OjpAuthException() => Failure.unauthorized,
  OjpHttpException(:final isServerError) =>
    isServerError ? Failure.serviceUnavailable : Failure.invalidData,
  OjpParseException() || OjpServiceException() => Failure.invalidData,
};

/// Führt [call] aus und verpackt das Ergebnis als [Result].
///
/// Nur [OjpException]s werden übersetzt; Programmierfehler (Errors) werden
/// bewusst nicht verschluckt.
Future<Result<T>> guardOjp<T>(Future<T> Function() call) async {
  try {
    return Result.ok(await call());
  } on OjpException catch (e) {
    return Result.err(failureFromOjp(e));
  }
}
