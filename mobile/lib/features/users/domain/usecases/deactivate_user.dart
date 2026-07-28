import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_failure.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

/// Toggles a [BusinessUser]'s active status. Deactivation never deletes the
/// profile or credential records — it just blocks login (enforced by the
/// backend's login check on `status`), so it can be reversed by calling
/// this again with `active: true`.
final class DeactivateUser {
  factory DeactivateUser({
    required BusinessUserRepository repository,
    required UuidGenerator uuidGenerator,
    required AuditLogger auditLogger,
    DateTime Function()? clock,
  }) =>
      DeactivateUser._(repository, uuidGenerator, auditLogger, clock ?? DateTime.now);

  DeactivateUser._(
    this._repository,
    this._uuidGenerator,
    this._auditLogger,
    this._clock,
  );

  final AuditLogger _auditLogger;
  final DateTime Function() _clock;
  final BusinessUserRepository _repository;
  final UuidGenerator _uuidGenerator;

  Future<BusinessUser> call(
    String userId, {
    required bool active,
    required String actorId,
  }) async {
    final BusinessUser? existing = await _repository.getUser(userId);
    if (existing == null) {
      throw const BusinessUserFailure(BusinessUserFailureType.notFound);
    }
    final BusinessUser saved = await _repository.updateUser(
      existing.copyWith(
        status: active ? UserAccountStatus.active : UserAccountStatus.inactive,
      ),
    );

    await _auditLogger.logEvent(
      AuditEvent(
        id: _uuidGenerator.generate(),
        eventType: AuditEventType.adminAction,
        actorId: actorId,
        timestamp: _clock().toUtc(),
        businessId: existing.businessId,
        details: <String, Object?>{
          'action': active ? 'User Reactivated' : 'User Deactivated',
          'targetUserId': userId,
        },
      ),
    );

    return saved;
  }
}
