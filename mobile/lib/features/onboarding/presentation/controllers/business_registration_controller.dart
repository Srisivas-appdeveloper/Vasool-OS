import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/domain/entities/register_business_credentials.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/onboarding/domain/usecases/register_business.dart';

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
/// preference onto the real administrator id (assigned by the backend) and
/// clears this one.
const String onboardingPendingBiometricUserId =
    'onboarding-registration-pending';

/// Orchestrates the wizard's final "Confirm Registration" step: create the
/// Business + Primary Administrator on the backend (which also signs the
/// administrator straight in — see `AuthenticationController.register`),
/// carry over the biometric preference already verified in the Security
/// step onto the real (backend-assigned) administrator id, then create the
/// local MPIN. The Business Profile/primary user themselves are not written
/// locally here — they're hydrated back down from the backend by
/// `SyncAfterLogin` right after the session is established.
final class BusinessRegistrationSubmitController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> submit({
    required RegisterBusinessInput business,
    required bool enableBiometrics,
  }) async {
    state = const AsyncLoading<void>();
    try {
      await ref
          .read(authenticationControllerProvider.notifier)
          .register(_toCredentials(business));
      // AuthenticationController.register() swallows its own errors into
      // its own AsyncValue (via AsyncValue.guard) rather than throwing —
      // the await above always completes normally even on failure. The
      // real cause (an AuthFailure carrying the backend's actual message,
      // or a specific connectivity diagnosis) lives in that state's
      // `.error`, and must be surfaced here rather than replaced with a
      // generic message, or every registration failure looks identical
      // regardless of its real cause.
      final AsyncValue<AuthSession?> authState = ref.read(
        authenticationControllerProvider,
      );
      final AuthSession? session = authState.value;
      if (session == null) {
        final Object? cause = authState.error;
        if (cause != null) {
          Error.throwWithStackTrace(
            cause,
            authState.stackTrace ?? StackTrace.current,
          );
        }
        throw StateError('Registered but sign-in did not complete.');
      }

      final biometrics = ref.read(biometricServiceProvider);
      if (enableBiometrics) {
        // The Security step already prompted for and verified the
        // fingerprint/Face ID challenge — just carry that confirmed
        // preference over to the real administrator id.
        await biometrics.setBiometricsEnabled(session.user.id, true);
      }
      await biometrics.setBiometricsEnabled(
        onboardingPendingBiometricUserId,
        false,
      );
      await ref.read(mpinServiceProvider).createMpin(session.user.id, business.mpin);

      state = const AsyncData<void>(null);
      return true;
    } on Object catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      return false;
    }
  }

  RegisterBusinessCredentials _toCredentials(RegisterBusinessInput business) =>
      RegisterBusinessCredentials(
        businessName: business.businessName,
        businessType: business.businessType.name,
        businessMobile: business.businessMobile,
        businessEmail: _nullableTrim(business.businessEmail),
        gstNumber: _nullableTrim(business.gstNumber),
        address: _nullableTrim(business.address),
        city: _nullableTrim(business.city),
        state: _nullableTrim(business.state),
        country: _nullableTrim(business.country),
        pinCode: _nullableTrim(business.pinCode),
        fullName: business.fullName,
        adminMobile: business.adminMobile,
        adminEmail: _nullableTrim(business.adminEmail),
        username: business.username,
        password: business.password,
      );

  String? _nullableTrim(String? value) {
    final String normalized = value?.trim() ?? '';
    return normalized.isEmpty ? null : normalized;
  }
}
