import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/core/security/mpin_service.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_failure.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

final class ResetUserMpin {
  factory ResetUserMpin({
    required BusinessUserRepository repository,
    required MpinService mpinService,
    required UuidGenerator uuidGenerator,
    required AuditLogger auditLogger,
    DateTime Function()? clock,
  }) => ResetUserMpin._(
    repository,
    mpinService,
    uuidGenerator,
    auditLogger,
    clock ?? DateTime.now,
  );

  ResetUserMpin._(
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

  Future<void> call(
    String userId, {
    required String newPin,
    required String actorId,
  }) async {
    final BusinessUser? existing = await _repository.getUser(userId);
    if (existing == null) {
      throw const BusinessUserFailure(BusinessUserFailureType.notFound);
    }
    await _mpinService.createMpin(userId, newPin);

    await _auditLogger.logEvent(
      AuditEvent(
        id: _uuidGenerator.generate(),
        eventType: AuditEventType.adminAction,
        actorId: actorId,
        timestamp: _clock().toUtc(),
        businessId: existing.businessId,
        details: <String, Object?>{
          'action': 'User MPIN Reset',
          'targetUserId': userId,
        },
      ),
    );
  }
}
