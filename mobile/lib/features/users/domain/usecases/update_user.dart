import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_failure.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

final class UpdateUserInput {
  const UpdateUserInput({
    required this.userId,
    required this.fullName,
    required this.phone,
    this.email,
  });

  final String? email;
  final String fullName;
  final String phone;
  final String userId;
}

final class UpdateUser {
  factory UpdateUser({
    required BusinessUserRepository repository,
    required UuidGenerator uuidGenerator,
    required AuditLogger auditLogger,
    DateTime Function()? clock,
  }) => UpdateUser._(repository, uuidGenerator, auditLogger, clock ?? DateTime.now);

  UpdateUser._(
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
    UpdateUserInput input, {
    required String actorId,
  }) async {
    final BusinessUser? existing = await _repository.getUser(input.userId);
    if (existing == null) {
      throw const BusinessUserFailure(BusinessUserFailureType.notFound);
    }
    final BusinessUser saved = await _repository.updateUser(
      existing.copyWith(
        fullName: input.fullName,
        phone: input.phone,
        email: input.email,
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
          'action': 'User Updated',
          'targetUserId': input.userId,
        },
      ),
    );

    return saved;
  }
}
