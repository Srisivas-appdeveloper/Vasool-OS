import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';

final NotifierProvider<BusinessRegistrationCompletedController, bool>
businessRegistrationCompletedProvider =
    NotifierProvider<BusinessRegistrationCompletedController, bool>(
      BusinessRegistrationCompletedController.new,
    );

/// Whether the one-time business registration wizard has been completed.
/// Backed by the same Hive-based [AppPreferences] box as
/// [onboardingCompletedProvider], so it survives app restarts without adding
/// a new storage dependency.
final class BusinessRegistrationCompletedController extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(appPreferencesProvider).readBusinessRegistrationCompleted();

  Future<void> complete() async {
    state = true;
    await ref
        .read(appPreferencesProvider)
        .writeBusinessRegistrationCompleted(true);
  }
}
