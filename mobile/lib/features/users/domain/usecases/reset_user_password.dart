import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_failure.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

/// Resets a team member's login password on the backend — see
/// [BusinessUserRepository] for why there is no local password store to
/// keep in sync.
final class ResetUserPassword {
  factory ResetUserPassword({
    required BusinessUserRepository repository,
    required UuidGenerator uuidGenerator,
    required AuditLogger auditLogger,
    DateTime Function()? clock,
  }) => ResetUserPassword._(
    repository,
    uuidGenerator,
    auditLogger,
    clock ?? DateTime.now,
  );

  ResetUserPassword._(
    this._repository,
    this._uuidGenerator,
    this._auditLogger,
    this._clock,
  );

  final AuditLogger _auditLogger;
  final DateTime Function() _clock;
  final BusinessUserRepository _repository;
  final UuidGenerator _uuidGenerator;

  Future<void> call(
    String userId, {
    required String newPassword,
    required String actorId,
  }) async {
    final BusinessUser? existing = await _repository.getUser(userId);
    if (existing == null) {
      throw const BusinessUserFailure(BusinessUserFailureType.notFound);
    }
    await _repository.resetPassword(userId: userId, newPassword: newPassword);

    await _auditLogger.logEvent(
      AuditEvent(
        id: _uuidGenerator.generate(),
        eventType: AuditEventType.adminAction,
        actorId: actorId,
        timestamp: _clock().toUtc(),
        businessId: existing.businessId,
        details: <String, Object?>{
          'action': 'User Password Reset',
          'targetUserId': userId,
        },
      ),
    );
  }
}
