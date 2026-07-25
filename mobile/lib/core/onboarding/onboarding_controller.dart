import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';

final NotifierProvider<OnboardingController, bool> onboardingCompletedProvider =
    NotifierProvider<OnboardingController, bool>(OnboardingController.new);

/// Whether the first-launch onboarding flow has been completed (Skip or Get
/// Started). Backed by the same Hive-based [AppPreferences] box used for
/// theme mode and locale, so it survives app restarts without adding a new
/// storage dependency.
final class OnboardingController extends Notifier<bool> {
  @override
  bool build() => ref.watch(appPreferencesProvider).readOnboardingCompleted();

  Future<void> complete() async {
    state = true;
    await ref.read(appPreferencesProvider).writeOnboardingCompleted(true);
  }
}
