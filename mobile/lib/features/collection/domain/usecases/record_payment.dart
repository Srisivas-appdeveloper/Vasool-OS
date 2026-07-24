import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_failure.dart';
import 'package:vasool_os/features/collection/domain/entities/payment_input.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';

final class RecordPayment {
  const RecordPayment(this._repository);

  final CollectionRepository _repository;

  Future<Collection> call(String collectionId, PaymentInput input) async {
    final Collection? current = await _repository.getCollection(collectionId);
    if (current == null) {
      throw const CollectionFailure(CollectionFailureType.notFound);
    }
    if (!current.isActionable) {
      throw const CollectionFailure(CollectionFailureType.invalidTransition);
    }
    if (input.amountMinor <= 0 ||
        input.amountMinor > current.remainingAmountMinor) {
      throw const CollectionFailure(CollectionFailureType.invalidPayment);
    }
    final int paid = current.paidAmountMinor + input.amountMinor;
    final int remaining = current.dueAmountMinor - paid;
    return _repository.saveCollection(
      current.copyWith(
        paidAmountMinor: paid,
        remainingAmountMinor: remaining,
        status: remaining == 0 ? PaymentStatus.paid : PaymentStatus.partial,
        paymentMethod: input.paymentMethod,
        paymentDate: input.paymentDate,
        notes: input.notes,
      ),
    );
  }
}
