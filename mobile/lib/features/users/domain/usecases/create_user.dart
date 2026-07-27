import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/core/security/mpin_service.dart';
import 'package:vasool_os/core/security/user_password_service.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_failure.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

final class CreateUserInput {
  const CreateUserInput({
    required this.businessId,
    required this.fullName,
    required this.username,
    required this.phone,
    required this.password,
    required this.mpin,
    required this.role,
    this.email,
  });

  final String businessId;
  final String? email;
  final String fullName;
  final String mpin;
  final String password;
  final String phone;
  final UserRole role;
  final String username;
}

/// Creates a new [BusinessUser] plus its password and MPIN credentials in
/// one orchestrated step. The repository only ever stores the profile;
/// credentials always go through [UserPasswordService]/[MpinService] so a
/// leaked profile record can never leak a secret alongside it.
final class CreateUser {
  factory CreateUser({
    required BusinessUserRepository repository,
    required UserPasswordService passwordService,
    required MpinService mpinService,
    required UuidGenerator uuidGenerator,
    required AuditLogger auditLogger,
    DateTime Function()? clock,
  }) => CreateUser._(
    repository,
    passwordService,
    mpinService,
    uuidGenerator,
    auditLogger,
    clock ?? DateTime.now,
  );

  CreateUser._(
    this._repository,
    this._passwordService,
    this._mpinService,
    this._uuidGenerator,
    this._auditLogger,
    this._clock,
  );

  final AuditLogger _auditLogger;
  final DateTime Function() _clock;
  final MpinService _mpinService;
  final UserPasswordService _passwordService;
  final BusinessUserRepository _repository;
  final UuidGenerator _uuidGenerator;

  Future<BusinessUser> call(
    CreateUserInput input, {
    required String actorId,
  }) async {
    if (await _repository.isUsernameTaken(input.username)) {
      throw const BusinessUserFailure(BusinessUserFailureType.usernameTaken);
    }

    final String userId = _uuidGenerator.generate();
    final DateTime now = _clock().toUtc();
    final BusinessUser saved = await _repository.saveUser(
      BusinessUser(
        id: userId,
        businessId: input.businessId,
        fullName: input.fullName,
        username: input.username,
        phone: input.phone,
        email: input.email,
        role: input.role,
        status: UserAccountStatus.active,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await _passwordService.register(userId: userId, password: input.password);
    await _mpinService.createMpin(userId, input.mpin);

    await _auditLogger.logEvent(
      AuditEvent(
        id: _uuidGenerator.generate(),
        eventType: AuditEventType.adminAction,
        actorId: actorId,
        timestamp: now,
        businessId: input.businessId,
        details: <String, Object?>{
          'action': 'User Created',
          'targetUserId': userId,
          'role': input.role.name,
        },
      ),
    );

    return saved;
  }
}
