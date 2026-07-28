import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_failure.dart';
import 'package:vasool_os/features/collection/domain/entities/edit_collection_input.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';

final class EditCollection {
  factory EditCollection({
    required CollectionRepository repository,
    required UuidGenerator uuidGenerator,
    required AuditLogger auditLogger,
    DateTime Function()? clock,
  }) => EditCollection._(
        repository,
        uuidGenerator,
        auditLogger,
        clock ?? DateTime.now,
      );

  EditCollection._(
    this._repository,
    this._uuidGenerator,
    this._auditLogger,
    this._clock,
  );

  final AuditLogger _auditLogger;
  final DateTime Function() _clock;
  final CollectionRepository _repository;
  final UuidGenerator _uuidGenerator;

  Future<Collection> call(
    String collectionId,
    EditCollectionInput input, {
    required String actorId,
    required UserRole actorRole,
  }) async {
    final Collection? current = await _repository.getCollection(collectionId);
    if (current == null) {
      throw const CollectionFailure(CollectionFailureType.notFound);
    }

    final bool canEdit = actorRole == UserRole.superAdmin ||
        actorRole == UserRole.partner ||
        actorRole == UserRole.manager ||
        (actorRole == UserRole.collector && current.collectorId == actorId);

    if (!canEdit) {
      throw const CollectionFailure(CollectionFailureType.unauthorized);
    }

    if (input.reason.trim().isEmpty) {
      throw const CollectionFailure(CollectionFailureType.invalidPayment);
    }

    if (input.amountMinor < 0 || input.amountMinor > current.dueAmountMinor) {
      throw const CollectionFailure(CollectionFailureType.invalidPayment);
    }

    final int paid = input.amountMinor;
    final int remaining = current.dueAmountMinor - paid;
    final PaymentStatus newStatus = remaining == 0
        ? PaymentStatus.paid
        : (paid > 0 ? PaymentStatus.partial : PaymentStatus.pending);

    final Collection updated = await _repository.saveCollection(
      current.copyWith(
        paidAmountMinor: paid,
        remainingAmountMinor: remaining,
        status: newStatus,
        paymentMethod: input.paymentMethod,
        paymentDate: input.paymentDate,
        notes: input.notes,
        syncStatus: CollectionSyncStatus.pending,
      ),
    );

    await _auditLogger.logEvent(
      AuditEvent(
        id: _uuidGenerator.generate(),
        eventType: AuditEventType.collectionUpdated,
        actorId: actorId,
        timestamp: _clock().toUtc(),
        details: <String, Object?>{
          'collectionId': collectionId,
          'oldAmountMinor': current.paidAmountMinor,
          'newAmountMinor': input.amountMinor,
          'oldPaymentMethod': current.paymentMethod.name,
          'newPaymentMethod': input.paymentMethod.name,
          'oldPaymentDate': current.paymentDate?.toIso8601String(),
          'newPaymentDate': input.paymentDate.toIso8601String(),
          'reason': input.reason,
          'editedBy': actorId,
          'editedAt': _clock().toUtc().toIso8601String(),
        },
      ),
    );

    return updated;
  }
}
