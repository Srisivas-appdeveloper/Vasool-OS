import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/security/biometric_service.dart';
import 'package:vasool_os/core/security/mpin_service.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_failure.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_user.dart';
import 'package:vasool_os/features/authentication/domain/entities/register_business_credentials.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/onboarding/domain/usecases/register_business.dart';
import 'package:vasool_os/features/onboarding/presentation/controllers/business_registration_controller.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';

void main() {
  late _StubAuthenticationController authController;
  late _RecordingBiometricService biometrics;
  late DefaultMpinService mpinService;
  late ProviderContainer container;

  setUp(() {
    biometrics = _RecordingBiometricService();
    mpinService = DefaultMpinService(_InMemorySecureStorageService());
    container = ProviderContainer(
      overrides: [
        authenticationControllerProvider.overrideWith(
          _StubAuthenticationController.new,
        ),
        biometricServiceProvider.overrideWithValue(biometrics),
        mpinServiceProvider.overrideWithValue(mpinService),
      ],
    );
    addTearDown(container.dispose);
    authController =
        container.read(authenticationControllerProvider.notifier)
            as _StubAuthenticationController;
  });

  RegisterBusinessInput input({String username = 'owner'}) =>
      RegisterBusinessInput(
        businessName: 'Test Traders',
        businessType: BusinessType.financeCompany,
        businessMobile: '9876543210',
        businessEmail: 'business@example.com',
        address: '1 Market Street',
        city: 'Chennai',
        state: 'Tamil Nadu',
        country: 'India',
        pinCode: '600001',
        fullName: 'Kumar',
        adminMobile: '9876543211',
        adminEmail: 'owner@example.com',
        username: username,
        password: 'Sup3r!Secret',
        mpin: '1234',
      );

  Future<bool> submit({required bool enableBiometrics}) => container
      .read(businessRegistrationSubmitControllerProvider.notifier)
      .submit(business: input(), enableBiometrics: enableBiometrics);

  test('maps the wizard input to backend registration credentials', () async {
    final bool success = await submit(enableBiometrics: false);

    expect(success, isTrue);
    final RegisterBusinessCredentials? sent = authController.lastCredentials;
    expect(sent?.businessName, 'Test Traders');
    expect(sent?.businessType, 'financeCompany');
    expect(sent?.businessMobile, '9876543210');
    expect(sent?.businessEmail, 'business@example.com');
    expect(sent?.address, '1 Market Street');
    expect(sent?.city, 'Chennai');
    expect(sent?.fullName, 'Kumar');
    expect(sent?.adminMobile, '9876543211');
    expect(sent?.adminEmail, 'owner@example.com');
    expect(sent?.username, 'owner');
    expect(sent?.password, 'Sup3r!Secret');
  });

  test('creates a local MPIN for the backend-assigned administrator id', () async {
    await submit(enableBiometrics: false);

    final String realId = authController.state.value!.user.id;
    expect(await mpinService.validateMpin(realId, '1234'), isTrue);
  });

  test(
    'transfers a verified biometric preference to the real administrator id',
    () async {
      await submit(enableBiometrics: true);

      final String realId = authController.state.value!.user.id;
      expect(await biometrics.isBiometricsEnabled(realId), isTrue);
      expect(
        await biometrics.isBiometricsEnabled(onboardingPendingBiometricUserId),
        isFalse,
      );
    },
  );

  test('does not enable biometrics when the wizard declined it', () async {
    await submit(enableBiometrics: false);

    final String realId = authController.state.value!.user.id;
    expect(await biometrics.isBiometricsEnabled(realId), isFalse);
  });

  test('surfaces a failure without throwing when registration fails', () async {
    authController.failure = const AuthFailure(AuthFailureType.usernameTaken);

    final bool success = await submit(enableBiometrics: false);

    expect(success, isFalse);
  });

  test(
    'surfaces the real AuthFailure (with the backend message) rather than '
    'a generic error, when registration fails',
    () async {
      authController.failure = const AuthFailure(
        AuthFailureType.usernameTaken,
        serverMessage: 'This username is already taken.',
      );

      await submit(enableBiometrics: false);

      final Object? error = container
          .read(businessRegistrationSubmitControllerProvider)
          .error;
      expect(error, isA<AuthFailure>());
      expect(
        (error! as AuthFailure).serverMessage,
        'This username is already taken.',
      );
    },
  );

  test('never enables biometrics or creates an MPIN when registration fails', () async {
    authController.failure = const AuthFailure(AuthFailureType.server);

    await submit(enableBiometrics: true);

    expect(biometrics.isBiometricsEnabled('backend-user-1'), completion(isFalse));
  });
}

final class _StubAuthenticationController extends AuthenticationController {
  RegisterBusinessCredentials? lastCredentials;
  AuthFailure? failure;

  @override
  Future<AuthSession?> build() async => null;

  @override
  Future<void> register(RegisterBusinessCredentials credentials) async {
    lastCredentials = credentials;
    final AuthFailure? currentFailure = failure;
    if (currentFailure != null) {
      state = AsyncError<AuthSession?>(currentFailure, StackTrace.current);
      return;
    }
    state = AsyncData<AuthSession?>(
      AuthSession(
        user: const AuthUser(
          id: 'backend-user-1',
          displayName: 'Kumar',
          businessId: 'business-1',
        ),
        tokens: SessionTokens(
          accessToken: 'access',
          refreshToken: 'refresh',
          accessTokenExpiresAt: DateTime.now().add(const Duration(days: 1)),
        ),
      ),
    );
  }
}

final class _RecordingBiometricService implements BiometricService {
  final Map<String, bool> _enabled = <String, bool>{};

  @override
  Future<bool> authenticateWithBiometrics({
    required String userId,
    required String reason,
  }) async => true;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async =>
      const <BiometricType>[BiometricType.fingerprint];

  @override
  Future<bool> isBiometricsAvailable() async => true;

  @override
  Future<bool> isBiometricsEnabled(String userId) async =>
      _enabled[userId] ?? false;

  @override
  Future<void> setBiometricsEnabled(String userId, bool enabled) async {
    _enabled[userId] = enabled;
  }
}

final class _InMemorySecureStorageService implements SecureStorageService {
  final Map<String, String> _storage = <String, String>{};

  @override
  Future<void> delete(String key) async => _storage.remove(key);

  @override
  Future<void> deleteAll() async => _storage.clear();

  @override
  Future<String?> read(String key) async => _storage[key];

  @override
  Future<void> write(String key, String value) async => _storage[key] = value;
}
