import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:meta/meta.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/journeys/data/demo_journey_planner.dart';
import 'package:oevi/features/journeys/data/ojp_journey_planner.dart';
import 'package:oevi/features/journeys/domain/journey.dart';
import 'package:oevi/features/nearby/application/nearby_controller.dart';
import 'package:oevi/features/nearby/domain/location.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';

/// Quelle der Verbindungen: echte API oder Demo.
final journeyPlannerProvider = Provider<JourneyPlanner>((ref) {
  final language = ref.watch(contentLanguageProvider);
  if (ref.watch(isDemoModeProvider)) {
    return DemoJourneyPlanner(
      clock: ref.watch(clockProvider),
      language: language,
    );
  }
  return OjpJourneyPlanner(
    ref.watch(ojpClientProvider(language)),
    clock: ref.watch(clockProvider),
  );
});

/// Eingaben der Verbindungssuche. Bleibt beim Tabwechsel erhalten, wird
/// aber nie gespeichert.
@immutable
final class JourneyForm {
  const new({this.from, this.to, this.time = const .now()});

  final JourneyPlace? from;
  final JourneyPlace? to;
  final JourneyTime time;

  /// Vollständig und sinnvoll → Anfrage, sonst `null`.
  JourneyQuery? get query {
    final f = from;
    final t = to;
    if (f == null || t == null || f == t) return null;
    return JourneyQuery(from: f, to: t, time: time);
  }
}

final journeyFormProvider =
    NotifierProvider<JourneyFormController, JourneyForm>(
      JourneyFormController.new,
    );

class JourneyFormController extends Notifier<JourneyForm> {
  @override
  JourneyForm build() => const JourneyForm();

  void setFrom(JourneyPlace? place) =>
      state = JourneyForm(from: place, to: state.to, time: state.time);

  void setTo(JourneyPlace? place) =>
      state = JourneyForm(from: state.from, to: place, time: state.time);

  void swap() =>
      state = JourneyForm(from: state.to, to: state.from, time: state.time);

  void setTime(JourneyTime time) =>
      state = JourneyForm(from: state.from, to: state.to, time: time);
}

/// Name für „Mein Standort“ gegenüber der API. Sie gibt ihn in den
/// Fusswegen zurück; die Oberfläche zeigt dafür den übersetzten Text.
const journeyHereName = 'Standort';

/// Ergebnis einer Suche.
sealed class JourneyOutcome {
  const new();
}

final class JourneysFound extends JourneyOutcome {
  const new(this.results);
  final JourneyResults results;
}

final class JourneysFailed extends JourneyOutcome {
  const new(this.failure);
  final Failure failure;
}

/// „Mein Standort“ liess sich nicht bestimmen.
final class JourneyNeedsLocation extends JourneyOutcome {
  const new(this.problem);
  final LocationProblem problem;
}

/// Verbindungen je Anfrage. „Mein Standort“ wird erst hier ermittelt (mit
/// Erlaubnis, nur im Vordergrund) und nur für diese Suche verwendet.
final FutureProviderFamily<JourneyOutcome, JourneyQuery> journeysProvider =
    FutureProvider.autoDispose.family<JourneyOutcome, JourneyQuery>((
      ref,
      query,
    ) async {
      final planner = ref.watch(journeyPlannerProvider);
      final location = ref.read(locationSourceProvider);

      Future<(ResolvedPlace?, LocationProblem?)> resolve(JourneyPlace p) async {
        switch (p) {
          case JourneyStopPlace(:final stop):
            return ((name: stop.name, stop: stop, position: null), null);
          case HerePlace():
            var permission = await location.permission();
            if (!permission.isGranted &&
                permission != LocationPermission.deniedForever) {
              permission = await location.requestPermission();
            }
            if (!permission.isGranted) {
              return (
                null,
                permission == LocationPermission.deniedForever
                    ? LocationProblem.permissionDeniedForever
                    : LocationProblem.permissionDenied,
              );
            }
            try {
              final pos = await location.currentPosition();
              return ((name: journeyHereName, stop: null, position: pos), null);
            } on LocationException catch (e) {
              return (null, e.problem);
            }
        }
      }

      final (from, fromProblem) = await resolve(query.from);
      if (fromProblem != null) return JourneyNeedsLocation(fromProblem);
      final (to, toProblem) = await resolve(query.to);
      if (toProblem != null) return JourneyNeedsLocation(toProblem);
      final result = await planner.plan(from: from!, to: to!, time: query.time);
      return switch (result) {
        Ok(:final value) => JourneysFound(value),
        Err(:final failure) => JourneysFailed(failure),
      };
    });
