import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_failure.dart';
import 'package:vasool_os/features/collection/domain/entities/payment_input.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';

final class MarkCollectionMissed {
  const MarkCollectionMissed(
    this._repository, {
    this.policy = const CollectionPolicy(),
  });

  final CollectionPolicy policy;
  final CollectionRepository _repository;

  Future<Collection> call(String collectionId, {required String notes}) async {
    final Collection? current = await _repository.getCollection(collectionId);
    if (current == null) {
      throw const CollectionFailure(CollectionFailureType.notFound);
    }
    if (!current.isActionable) {
      throw const CollectionFailure(CollectionFailureType.invalidTransition);
    }
    if (policy.requireMissedNotes && notes.trim().isEmpty) {
      throw const CollectionFailure(CollectionFailureType.notesRequired);
    }
    return _repository.saveCollection(
      current.copyWith(status: PaymentStatus.missed, notes: notes),
    );
  }
}
