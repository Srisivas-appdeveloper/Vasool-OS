import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/payment_input.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_details_controller.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_list_controller.dart';
import 'package:vasool_os/features/collection/presentation/providers/collection_providers.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_details_controller.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_list_controller.dart';

final AsyncNotifierProvider<CollectionActionController, void>
collectionActionControllerProvider =
    AsyncNotifierProvider<CollectionActionController, void>(
      CollectionActionController.new,
    );

final class CollectionActionController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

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
      ref.invalidate(collectionDetailsProvider(collectionId));
      ref.invalidate(collectionListControllerProvider);
      ref.invalidate(customerDetailsProvider(updated.customerId));
      ref.invalidate(customerListControllerProvider);
      return updated;
    } on Object catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      return null;
    }
  }
}
