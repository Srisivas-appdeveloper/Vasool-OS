import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/onboarding/business_registration_controller.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/onboarding/domain/usecases/register_business.dart';
import 'package:vasool_os/features/onboarding/presentation/providers/onboarding_providers.dart';

final AsyncNotifierProvider<BusinessRegistrationSubmitController, void>
businessRegistrationSubmitControllerProvider =
    AsyncNotifierProvider<BusinessRegistrationSubmitController, void>(
      BusinessRegistrationSubmitController.new,
    );

/// Biometrics are stored per-user (see [BiometricService]), but the wizard's
/// Security step verifies the fingerprint/Face ID prompt *before* the
/// Primary Administrator account exists. This id is a throwaway
/// secure-storage slot for that pre-account verification step —
/// [BusinessRegistrationSubmitController.submit] transfers the confirmed
/// preference onto the real administrator id and clears this one.
const String onboardingPendingBiometricUserId =
    'onboarding-registration-pending';

/// Orchestrates the wizard's final "Confirm Registration" step: create the
/// business + Primary Administrator account (profile, password and MPIN are
/// all handled together by `RegisterBusiness`), carry over the biometric
/// preference already verified in the Security step, then sign the
/// administrator straight in and mark registration complete — in that
/// order, so a mid-way failure never leaves
/// [businessRegistrationCompletedProvider] flipped without a working account
/// behind it.
final class BusinessRegistrationSubmitController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> submit({
    required RegisterBusinessInput business,
    required bool enableBiometrics,
  }) async {
    state = const AsyncLoading<void>();
    try {
      final RegisterBusinessResult result =
          await ref.read(registerBusinessProvider).call(business);
      final biometrics = ref.read(biometricServiceProvider);
      if (enableBiometrics) {
        // The Security step already prompted for and verified the
        // fingerprint/Face ID challenge — just carry that confirmed
        // preference over to the real administrator id.
        await biometrics.setBiometricsEnabled(result.administrator.id, true);
      }
      await biometrics.setBiometricsEnabled(
        onboardingPendingBiometricUserId,
        false,
      );
      await ref
          .read(authenticationControllerProvider.notifier)
          .login(identifier: business.username, password: business.password);
      final bool signedIn =
          ref.read(authenticationControllerProvider).value != null;
      if (!signedIn) {
        throw StateError('Registered but sign-in did not complete.');
      }
      await ref.read(businessRegistrationCompletedProvider.notifier).complete();
      state = const AsyncData<void>(null);
      return true;
    } on Object catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      return false;
    }
  }
}
