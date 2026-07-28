import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/core/security/mpin_service.dart';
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

/// Creates a new [BusinessUser] on the backend (profile + password in one
/// call — the backend is the only place a login password is ever stored,
/// see [BusinessUserRepository]) and an MPIN locally: MPIN stays a
/// device-local quick-unlock secret, unaffected by the backend-auth
/// migration.
final class CreateUser {
  factory CreateUser({
    required BusinessUserRepository repository,
    required MpinService mpinService,
    required UuidGenerator uuidGenerator,
    required AuditLogger auditLogger,
    DateTime Function()? clock,
  }) => CreateUser._(
    repository,
    mpinService,
    uuidGenerator,
    auditLogger,
    clock ?? DateTime.now,
  );

  CreateUser._(
    this._repository,
    this._mpinService,
    this._uuidGenerator,
    this._auditLogger,
    this._clock,
  );

  final AuditLogger _auditLogger;
  final DateTime Function() _clock;
  final MpinService _mpinService;
  final BusinessUserRepository _repository;
  final UuidGenerator _uuidGenerator;

  Future<BusinessUser> call(
    CreateUserInput input, {
    required String actorId,
  }) async {
    // A fast local pre-check for good UX — the backend remains the
    // authoritative source of truth and is checked again on the create
    // call itself (see BusinessUserRepositoryImpl.createUser).
    if (await _repository.isUsernameTaken(input.username)) {
      throw const BusinessUserFailure(BusinessUserFailureType.usernameTaken);
    }

    final BusinessUser saved = await _repository.createUser(
      fullName: input.fullName,
      username: input.username,
      phone: input.phone,
      email: input.email,
      password: input.password,
      role: input.role,
    );
    await _mpinService.createMpin(saved.id, input.mpin);

    await _auditLogger.logEvent(
      AuditEvent(
        id: _uuidGenerator.generate(),
        eventType: AuditEventType.adminAction,
        actorId: actorId,
        timestamp: _clock().toUtc(),
        businessId: input.businessId,
        details: <String, Object?>{
          'action': 'User Created',
          'targetUserId': saved.id,
          'role': input.role.name,
        },
      ),
    );

    return saved;
  }
}
