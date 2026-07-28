import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/security/current_user_id_provider.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/core/security/session_controller.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/core/sync/sync_providers.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/domain/entities/login_credentials.dart';
import 'package:vasool_os/features/authentication/domain/entities/register_business_credentials.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_providers.dart';

final AsyncNotifierProvider<AuthenticationController, AuthSession?>
authenticationControllerProvider =
    AsyncNotifierProvider<AuthenticationController, AuthSession?>(
      AuthenticationController.new,
    );

final NotifierProvider<PasswordVisibilityController, bool>
passwordVisibilityProvider =
    NotifierProvider<PasswordVisibilityController, bool>(
      PasswordVisibilityController.new,
    );

class AuthenticationController extends AsyncNotifier<AuthSession?>
    implements
        TokenRefreshHandler,
        SessionInvalidationHandler,
        CurrentUserIdProvider {
  static const Duration _refreshLeadTime = Duration(minutes: 1);
  static const Duration _refreshRetryDelay = Duration(seconds: 30);

  Future<SessionTokens?>? _refreshInFlight;
  bool _isSigningOut = false;
  Timer? _sessionTimer;

  @override
  String? get currentUserId => state.value?.user.id;

  @override
  Future<AuthSession?> build() async {
    ref.onDispose(() => _sessionTimer?.cancel());
    ref.watch(tokenRefreshHandlerProvider).delegate = this;
    ref.watch(sessionInvalidationHandlerProvider).delegate = this;
    ref.watch(currentUserIdProvider).delegate = this;

    final AuthSession? restored = await ref
        .watch(restoreAuthenticationProvider)
        .call();
    await _synchronizeRouterSession(restored?.tokens);
    if (restored != null) {
      _scheduleSessionCheck(restored.tokens);
    }
    return restored;
  }

  @override
  Future<void> invalidate() async {
    _sessionTimer?.cancel();
    state = const AsyncData<AuthSession?>(null);
    await ref.read(sessionControllerProvider.notifier).signOut();
  }

  Future<void> login({
    required String identifier,
    required String password,
  }) async {
    state = const AsyncLoading<AuthSession?>();
    state = await AsyncValue.guard<AuthSession?>(() async {
      final AuthSession session = await ref
          .read(loginProvider)
          .call(LoginCredentials(identifier: identifier, password: password));
      ref.read(appLoggerProvider).info('Login success', <String, Object?>{
        'userId': session.user.id,
        'businessId': session.user.businessId,
        'accessTokenExpiresAt': session.tokens.accessTokenExpiresAt
            .toIso8601String(),
      });
      await _synchronizeRouterSession(session.tokens);
      _scheduleSessionCheck(session.tokens);
      return session;
    });
    _startInitialSync();
  }

  /// Creates the Business + Primary Administrator on the backend and signs
  /// the administrator straight in — the backend-issued tokens are
  /// persisted and the session activated exactly like [login], since
  /// registration doubles as this device's first login.
  Future<void> register(RegisterBusinessCredentials credentials) async {
    state = const AsyncLoading<AuthSession?>();
    state = await AsyncValue.guard<AuthSession?>(() async {
      final AuthSession session = await ref
          .read(registerProvider)
          .call(credentials);
      await _synchronizeRouterSession(session.tokens);
      _scheduleSessionCheck(session.tokens);
      return session;
    });
    _startInitialSync();
  }

  /// Fire-and-forget download of all business data from the backend.
  ///
  /// Must run only AFTER [state] holds the authenticated session: the
  /// initial sync reads business-scoped providers (customer/collection local
  /// data sources) that throw while the session is still loading, and that
  /// failure must never be misreported as a failed login.
  void _startInitialSync() {
    if (state.value == null) {
      ref.read(appLoggerProvider).warning(
        'Initial sync skipped: no authenticated session after login/register',
      );
      return;
    }
    unawaited(_logSyncPreflightThenStart());
  }

  Future<void> _logSyncPreflightThenStart() async {
    final NetworkStatus connectivity = await ref
        .read(connectivityServiceProvider)
        .currentStatus();
    final int pendingQueueCount = (await ref
            .read(syncQueueProvider)
            .pending(limit: 100000))
        .length;
    ref.read(appLoggerProvider).info('Starting initial sync after login', <String, Object?>{
      'connectivity': connectivity.name,
      'pendingQueueCountBeforeSync': pendingQueueCount,
    });
    await ref.read(syncAfterLoginProvider).call();
  }

  Future<void> logout() async {
    _sessionTimer?.cancel();
    _isSigningOut = true;
    state = const AsyncLoading<AuthSession?>();
    state = await AsyncValue.guard<AuthSession?>(() async {
      try {
        await _refreshInFlight;
      } on Object {
        // Logout still clears local credentials after a failed refresh.
      }
      await ref.read(logoutProvider).call();
      await _synchronizeRouterSession(null);
      return null;
    });
    _isSigningOut = false;
  }

  @override
  Future<SessionTokens?> refresh(SessionTokens currentSession) async {
    final Future<SessionTokens?> operation =
        _refreshInFlight ??
        ref.read(refreshAuthenticationProvider).call(currentSession);
    _refreshInFlight = operation;
    SessionTokens? refreshed;
    try {
      refreshed = await operation;
    } finally {
      if (identical(_refreshInFlight, operation)) {
        _refreshInFlight = null;
      }
    }
    if (_isSigningOut) {
      return refreshed;
    }
    if (refreshed == null) {
      await invalidate();
      return null;
    }

    _scheduleSessionCheck(refreshed);
    final AuthSession? current = state.value;
    if (current != null) {
      state = AsyncData<AuthSession?>(current.copyWith(tokens: refreshed));
    }
    await _synchronizeRouterSession(refreshed);
    return refreshed;
  }

  Future<void> retryRestore() async {
    state = const AsyncLoading<AuthSession?>();
    state = await AsyncValue.guard<AuthSession?>(() async {
      final AuthSession? restored = await ref
          .read(restoreAuthenticationProvider)
          .call();
      await _synchronizeRouterSession(restored?.tokens);
      if (restored != null) {
        _scheduleSessionCheck(restored.tokens);
      }
      return restored;
    });
  }

  Future<void> _synchronizeRouterSession(SessionTokens? tokens) =>
      tokens == null
      ? ref.read(sessionControllerProvider.notifier).signOut()
      : ref.read(sessionControllerProvider.notifier).accept(tokens);

  Duration _boundedRetryDelay(DateTime? refreshExpiry) {
    if (refreshExpiry == null) {
      return _refreshRetryDelay;
    }
    final Duration untilExpiry = refreshExpiry.difference(
      DateTime.now().toUtc(),
    );
    if (untilExpiry <= Duration.zero) {
      return Duration.zero;
    }
    return untilExpiry < _refreshRetryDelay ? untilExpiry : _refreshRetryDelay;
  }

  Future<void> _refreshWhenDue(SessionTokens tokens) async {
    final DateTime now = DateTime.now().toUtc();
    final DateTime? refreshExpiry = tokens.refreshTokenExpiresAt;
    if (refreshExpiry != null && !now.isBefore(refreshExpiry)) {
      await invalidate();
      return;
    }
    try {
      await refresh(tokens);
    } on Object {
      // Preserve a valid local session during transient connectivity failures.
      _sessionTimer = Timer(
        _boundedRetryDelay(refreshExpiry),
        () => unawaited(_refreshWhenDue(tokens)),
      );
    }
  }

  void _scheduleSessionCheck(SessionTokens tokens) {
    _sessionTimer?.cancel();
    final DateTime now = DateTime.now().toUtc();
    final DateTime refreshAt = tokens.accessTokenExpiresAt.subtract(
      _refreshLeadTime,
    );
    final DateTime? refreshExpiry = tokens.refreshTokenExpiresAt;
    DateTime nextCheck = refreshAt;
    if (refreshExpiry != null && refreshExpiry.isBefore(nextCheck)) {
      nextCheck = refreshExpiry;
    }
    final Duration delay = nextCheck.isAfter(now)
        ? nextCheck.difference(now)
        : Duration.zero;
    _sessionTimer = Timer(delay, () => unawaited(_refreshWhenDue(tokens)));
  }
}

final class PasswordVisibilityController extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}
