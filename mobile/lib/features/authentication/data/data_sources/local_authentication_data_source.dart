import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/core/security/user_password_service.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:vasool_os/features/authentication/data/models/authentication_models.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_failure.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/settings/domain/repositories/settings_repository.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

/// On-device implementation of [AuthenticationRemoteDataSource]. Used until a
/// real backend registration/authentication API exists — swapping this back
/// out for [ApiAuthenticationRemoteDataSource] is the only change needed to
/// move to a real backend, since [AuthenticationRepositoryImpl] and
/// everything above it only depend on the [AuthenticationRemoteDataSource]
/// interface.
///
/// Every user of a business logs in with their own username/password —
/// [identifier] is looked up against [BusinessUserRepository] first, then
/// the matched user's own credential slot is verified, so no two users ever
/// share one login.
final class LocalAuthenticationDataSource
    implements AuthenticationRemoteDataSource {
  const LocalAuthenticationDataSource(
    this._users,
    this._passwordService,
    this._settings,
    this._uuid,
    this._auditLogger,
  );

  static const Duration _accessTokenTtl = Duration(hours: 12);
  static const Duration _refreshTokenTtl = Duration(days: 365);

  final AuditLogger _auditLogger;
  final UserPasswordService _passwordService;
  final SettingsRepository _settings;
  final UuidGenerator _uuid;
  final BusinessUserRepository _users;

  @override
  Future<AuthenticationResponseModel> login(LoginRequestModel request) async {
    final BusinessUser? user = await _users.findByUsername(request.identifier);
    if (user == null || !user.isActive) {
      await _logLoginFailed(request.identifier);
      throw const AuthFailure(AuthFailureType.invalidCredentials);
    }
    final bool matches = await _passwordService.verifyPassword(
      userId: user.id,
      password: request.password,
    );
    if (!matches) {
      await _logLoginFailed(request.identifier, userId: user.id);
      throw const AuthFailure(AuthFailureType.invalidCredentials);
    }

    final business = await _settings.getBusinessProfile();
    await _auditLogger.logEvent(
      AuditEvent(
        id: _uuid.generate(),
        eventType: AuditEventType.loginSuccess,
        actorId: user.id,
        timestamp: DateTime.now().toUtc(),
        businessId: business.id,
      ),
    );

    return AuthenticationResponseModel(
      user: AuthUserModel(
        id: user.id,
        displayName: user.fullName,
        businessId: business.id,
        phone: user.phone,
        email: user.email,
        roles: <String>[user.role.name],
      ),
      tokens: _issueTokens(businessId: business.id),
    );
  }

  @override
  Future<void> logout(RefreshTokenRequestModel request) async {
    // Nothing server-side to revoke for an on-device session.
  }

  @override
  Future<SessionTokensModel> refresh(RefreshTokenRequestModel request) async =>
      _issueTokens(businessId: null);

  Future<void> _logLoginFailed(String identifier, {String? userId}) async {
    await _auditLogger.logEvent(
      AuditEvent(
        id: _uuid.generate(),
        eventType: AuditEventType.loginFailed,
        actorId: userId ?? identifier,
        timestamp: DateTime.now().toUtc(),
        status: 'FAILURE',
      ),
    );
  }

  SessionTokensModel _issueTokens({required String? businessId}) {
    final DateTime now = DateTime.now().toUtc();
    return SessionTokensModel(
      accessToken: _uuid.generate(),
      refreshToken: _uuid.generate(),
      accessTokenExpiresAt: now.add(_accessTokenTtl),
      refreshTokenExpiresAt: now.add(_refreshTokenTtl),
      businessId: businessId,
    );
  }
}
