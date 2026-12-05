import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/routines/application/routines_controller.dart';

/// Ist das Onboarding erledigt? Wer schon Favoriten oder Routinen hat
/// (bestehende Installation), sieht es nicht.
final onboardingDoneProvider = NotifierProvider<OnboardingController, bool>(
  OnboardingController.new,
);

class OnboardingController extends Notifier<bool> {
  static const key = 'onboarding.done.v1';

  @override
  bool build() {
    final stored = ref.read(sharedPreferencesProvider).getBool(key);
    if (stored != null) return stored;
    return ref.read(favoritesProvider).isNotEmpty ||
        ref.read(routinesProvider).isNotEmpty;
  }

  /// Fertig oder übersprungen: nie wieder zeigen.
  Future<void> finish() async {
    state = true;
    await ref.read(sharedPreferencesProvider).setBool(key, true);
  }
}
