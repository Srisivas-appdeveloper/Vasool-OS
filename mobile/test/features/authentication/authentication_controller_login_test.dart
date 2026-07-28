import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/security/session_manager.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';
import 'package:vasool_os/core/sync/sync_providers.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_user.dart';
import 'package:vasool_os/features/authentication/domain/entities/login_credentials.dart';
import 'package:vasool_os/features/authentication/domain/entities/register_business_credentials.dart';
import 'package:vasool_os/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_providers.dart';
import 'package:vasool_os/features/collection/presentation/providers/collection_providers.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';
import 'package:vasool_os/features/settings/presentation/providers/settings_providers.dart';
import 'package:vasool_os/features/users/presentation/providers/business_user_providers.dart';

import 'sync_after_login_test_fakes.dart';

final class _FakeConnectivityService implements ConnectivityService {
  @override
  Stream<NetworkStatus> get changes => const Stream<NetworkStatus>.empty();

  @override
  Future<NetworkStatus> currentStatus() async => NetworkStatus.online;
}

final class _FakeSyncQueue implements SyncQueue {
  @override
  Future<void> enqueue(SyncJob job) async {}

  @override
  Future<List<SyncJob>> pending({int limit = 50, SyncPriority? priority}) async =>
      const <SyncJob>[];

  @override
  Future<List<SyncJob>> failed({int limit = 50}) async => const <SyncJob>[];

  @override
  Future<void> updateJob(SyncJob job) async {}

  @override
  Future<void> removeJob(String jobId) async {}

  @override
  Future<void> clearAll() async {}

  @override
  Stream<int> watchPendingCount() => Stream<int>.value(0);

  @override
  Stream<int> watchFailedCount() => Stream<int>.value(0);
}

final class _MemorySecureStorage implements SecureStorageService {
  final Map<String, String> values = <String, String>{};

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<void> deleteAll() async => values.clear();

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

final class _FakeAuthenticationRepository implements AuthenticationRepository {
  AuthSession? session;

  @override
  Future<AuthSession> login(LoginCredentials credentials) async => session!;

  @override
  Future<AuthSession> register(RegisterBusinessCredentials credentials) =>
      throw UnimplementedError();

  @override
  Future<void> logout() async {}

  @override
  Future<AuthSession?> restoreSession() async => null;

  @override
  Future<SessionTokens?> refresh(SessionTokens currentSession) async => null;
}

void main() {
  group('AuthenticationController.login', () {
    late _FakeAuthenticationRepository repository;
    late StubSettingsRepository settingsRepository;
    late StubBusinessUserRepository businessUserRepository;
    late ProviderContainer container;

    setUp(() {
      repository = _FakeAuthenticationRepository()
        ..session = AuthSession(
          user: const AuthUser(
            id: 'u1',
            displayName: 'Test User',
            businessId: 'b1',
          ),
          tokens: SessionTokens(
            accessToken: 'access',
            refreshToken: 'refresh',
            accessTokenExpiresAt: DateTime.now().toUtc().add(
              const Duration(hours: 1),
            ),
            // The backend always sets this on every real token response
            // (see TokenService.create_pair) — customerBusinessIdProvider
            // now reads it from here rather than from
            // authenticationControllerProvider itself, specifically to
            // avoid a circular dependency when the initial sync is
            // triggered from inside AuthenticationController.
            businessId: 'b1',
          ),
        );
      settingsRepository = StubSettingsRepository();
      businessUserRepository = StubBusinessUserRepository();

      container = ProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(_MemorySecureStorage()),
          sessionManagerProvider.overrideWithValue(
            SessionManager(_MemorySecureStorage()),
          ),
          appLoggerProvider.overrideWithValue(RecordingLogger()),
          tokenRefreshHandlerProvider.overrideWithValue(
            DelegatingTokenRefreshHandler(),
          ),
          sessionInvalidationHandlerProvider.overrideWithValue(
            DelegatingSessionInvalidationHandler(),
          ),
          connectivityServiceProvider.overrideWithValue(
            _FakeConnectivityService(),
          ),
          syncQueueProvider.overrideWithValue(_FakeSyncQueue()),
          authenticationRepositoryProvider.overrideWithValue(repository),
          settingsRepositoryProvider.overrideWithValue(settingsRepository),
          businessUserRepositoryProvider.overrideWithValue(
            businessUserRepository,
          ),
          customerApiServiceProvider.overrideWithValue(FakeCustomerApiService()),
          collectionApiServiceProvider.overrideWithValue(
            FakeCollectionApiService(),
          ),
          // Keep the REAL businessId dependency of the local data sources:
          // it throws while no authenticated session exists. This is what
          // turned a successful API login into a "could not sign you in"
          // error when the initial sync was kicked off during the loading
          // state — the regression this test guards.
          customerLocalDataSourceProvider.overrideWith((Ref ref) {
            ref.watch(customerBusinessIdProvider);
            return FakeCustomerLocalDataSource();
          }),
          collectionLocalDataSourceProvider.overrideWith((Ref ref) {
            ref.watch(customerBusinessIdProvider);
            return FakeCollectionLocalDataSource();
          }),
        ],
      );
      addTearDown(container.dispose);
    });

    test('completes with the session and starts the initial sync only after '
        'the session is in state', () async {
      await container.read(authenticationControllerProvider.future);

      final AuthenticationController controller = container.read(
        authenticationControllerProvider.notifier,
      );
      await controller.login(identifier: 'tester', password: 'secret');

      final AsyncValue<AuthSession?> state = container.read(
        authenticationControllerProvider,
      );
      // The regression: a successful API login ended in AsyncError because
      // the initial sync read business-scoped providers mid-loading.
      expect(state.hasError, isFalse);
      expect(state.value?.user.id, 'u1');
      expect(state.value?.user.businessId, 'b1');

      // The fire-and-forget initial sync runs after login returns; let it
      // complete and prove it could resolve the business-scoped providers.
      await pumpEventQueue();
      await pumpEventQueue();
      expect(settingsRepository.refreshCalls, 1);
      expect(businessUserRepository.refreshCalls, 1);
    });
  });
}
