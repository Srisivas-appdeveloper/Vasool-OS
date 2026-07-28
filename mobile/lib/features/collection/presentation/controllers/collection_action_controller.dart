import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_invalidator.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_user.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/edit_collection_input.dart';
import 'package:vasool_os/features/collection/domain/entities/payment_input.dart';
import 'package:vasool_os/features/collection/presentation/providers/collection_providers.dart';

final AsyncNotifierProvider<CollectionActionController, void>
collectionActionControllerProvider =
    AsyncNotifierProvider<CollectionActionController, void>(
      CollectionActionController.new,
    );

final class CollectionActionController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<Collection?> edit(String collectionId, EditCollectionInput input) {
    final session = ref.read(authenticationControllerProvider).value;
    if (session == null) {
      throw StateError('An authenticated user is required to edit collections.');
    }
    return _execute(
      collectionId,
      () => ref.read(editCollectionProvider).call(
            collectionId,
            input,
            actorId: session.user.id,
            actorRole: session.user.role,
          ),
    );
  }

  Future<Collection?> cancel(
    String collectionId, {
    required String notes,
    required bool confirmed,
  }) => _execute(
    collectionId,
    () => ref
        .read(cancelCollectionProvider)
        .call(collectionId, notes: notes, confirmed: confirmed),
  );

  Future<Collection?> markMissed(
    String collectionId, {
    required String notes,
  }) => _execute(
    collectionId,
    () =>
        ref.read(markCollectionMissedProvider).call(collectionId, notes: notes),
  );

  Future<Collection?> record(String collectionId, PaymentInput input) =>
      _execute(
        collectionId,
        () => ref.read(recordPaymentProvider).call(collectionId, input),
      );

  Future<Collection?> retry(String collectionId) => _execute(
    collectionId,
    () => ref.read(retryCollectionSyncProvider).call(collectionId),
  );

  Future<Collection?> skip(
    String collectionId, {
    required CollectionSkipReason reason,
    String notes = '',
  }) => _execute(
    collectionId,
    () => ref
        .read(skipCollectionProvider)
        .call(collectionId, reason: reason, notes: notes),
  );

  Future<Collection?> _execute(
    String collectionId,
    Future<Collection> Function() operation,
  ) async {
    state = const AsyncLoading<void>();
    try {
      final Collection updated = await operation();
      state = const AsyncData<void>(null);
      ref.read(appInvalidatorProvider).invalidateCollections(
            collectionId: collectionId,
            customerId: updated.customerId,
          );
      return updated;
    } on Object catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      return null;
    }
  }
}
