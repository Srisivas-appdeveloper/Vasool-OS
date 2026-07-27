import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/geo_position.dart';
import 'package:vasool_os/features/collection/domain/entities/payment_input.dart';
import 'package:vasool_os/features/collection/domain/entities/route_sort_mode.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_action_controller.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_list_controller.dart';
import 'package:vasool_os/features/collection/presentation/providers/route_order_providers.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_details_controller.dart';

final AsyncNotifierProvider<
  TodayCollectionWorkflowController,
  TodayCollectionWorkflowState
>
todayCollectionWorkflowControllerProvider =
    AsyncNotifierProvider<
      TodayCollectionWorkflowController,
      TodayCollectionWorkflowState
    >(TodayCollectionWorkflowController.new);

/// Today's pending customers, ordered per the current [RouteSortMode]. A
/// derived provider (not controller state) so it recomputes automatically
/// whenever the pending list, sort mode, or position changes.
final FutureProvider<List<Collection>> rankedTodayPendingProvider =
    FutureProvider<List<Collection>>((Ref ref) async {
      final CollectionListState pendingState = await ref.watch(
        collectionListControllerProvider(CollectionListKind.todayPending).future,
      );
      final TodayCollectionWorkflowState workflow = await ref.watch(
        todayCollectionWorkflowControllerProvider.future,
      );
      final List<Collection> pending = pendingState.items;
      if (pending.isEmpty) {
        return pending;
      }

      final List<Customer> customers = (await Future.wait(
        pending.map(
          (Collection item) =>
              ref.watch(customerDetailsProvider(item.customerId).future),
        ),
      )).whereType<Customer>().toList(growable: false);

      final String collectorId = workflow.collectorId;
      final List<String> manualOrder = await ref
          .watch(routeOrderRepositoryProvider)
          .getManualOrder(collectorId, DateTime.now());
      final Map<String, double> learnedRanks =
          workflow.sortMode == RouteSortMode.learned
          ? await ref
                .watch(routeOrderRepositoryProvider)
                .getLearnedAverageRanks(collectorId)
          : const <String, double>{};

      final List<Customer> ranked = ref
          .watch(rankCustomersForRouteProvider)
          .call(
            customers: customers,
            mode: workflow.sortMode,
            currentPosition: workflow.currentPosition,
            learnedRanks: learnedRanks,
            manualOrder: manualOrder,
          );

      final Map<String, Collection> byCustomerId = <String, Collection>{
        for (final Collection item in pending) item.customerId: item,
      };
      return ranked
          .map((Customer customer) => byCustomerId[customer.id])
          .whereType<Collection>()
          .toList(growable: false);
    });

final class TodayCollectionWorkflowState extends Equatable {
  const TodayCollectionWorkflowState({
    required this.collectorId,
    required this.sortMode,
    this.currentPosition,
    this.isLocating = false,
  });

  final String collectorId;
  final GeoPosition? currentPosition;
  final bool isLocating;
  final RouteSortMode sortMode;

  TodayCollectionWorkflowState copyWith({
    RouteSortMode? sortMode,
    GeoPosition? currentPosition,
    bool clearPosition = false,
    bool? isLocating,
  }) => TodayCollectionWorkflowState(
    collectorId: collectorId,
    sortMode: sortMode ?? this.sortMode,
    currentPosition: clearPosition
        ? null
        : currentPosition ?? this.currentPosition,
    isLocating: isLocating ?? this.isLocating,
  );

  @override
  List<Object?> get props => <Object?>[
    collectorId,
    sortMode,
    currentPosition,
    isLocating,
  ];
}

final class TodayCollectionWorkflowController
    extends AsyncNotifier<TodayCollectionWorkflowState> {
  @override
  Future<TodayCollectionWorkflowState> build() async {
    final String collectorId = _collectorId();
    final RouteSortMode mode = await ref
        .read(routeOrderRepositoryProvider)
        .getSortMode(collectorId);
    return TodayCollectionWorkflowState(
      collectorId: collectorId,
      sortMode: mode,
    );
  }

  Future<void> setSortMode(RouteSortMode mode) async {
    final TodayCollectionWorkflowState current = await future;
    await ref
        .read(routeOrderRepositoryProvider)
        .saveSortMode(current.collectorId, mode);
    state = AsyncData<TodayCollectionWorkflowState>(
      current.copyWith(sortMode: mode),
    );
    if (mode == RouteSortMode.nearest && current.currentPosition == null) {
      await refreshLocation();
    }
  }

  Future<void> refreshLocation() async {
    final TodayCollectionWorkflowState current = await future;
    state = AsyncData<TodayCollectionWorkflowState>(
      current.copyWith(isLocating: true),
    );
    final GeoPosition? position = await ref
        .read(locationServiceProvider)
        .getCurrentPosition();
    final TodayCollectionWorkflowState latest = state.value ?? current;
    state = AsyncData<TodayCollectionWorkflowState>(
      latest.copyWith(
        currentPosition: position,
        clearPosition: position == null,
        isLocating: false,
      ),
    );
  }

  Future<void> reorderManually(List<String> customerIdsInOrder) async {
    final TodayCollectionWorkflowState current = await future;
    await ref
        .read(routeOrderRepositoryProvider)
        .saveManualOrder(current.collectorId, DateTime.now(), customerIdsInOrder);
    ref.invalidateSelf();
  }

  Future<Collection?> collectAndAdvance(
    String collectionId,
    String customerId,
    PaymentInput input,
  ) async {
    final Collection? updated = await ref
        .read(collectionActionControllerProvider.notifier)
        .record(collectionId, input);
    if (updated != null) {
      final TodayCollectionWorkflowState current = await future;
      await ref
          .read(routeOrderRepositoryProvider)
          .recordCompletion(
            collectorId: current.collectorId,
            customerId: customerId,
            date: DateTime.now(),
          );
    }
    return updated;
  }

  Future<Collection?> skip(
    String collectionId,
    String customerId, {
    required CollectionSkipReason reason,
    String notes = '',
  }) async {
    final Collection? updated = await ref
        .read(collectionActionControllerProvider.notifier)
        .skip(collectionId, reason: reason, notes: notes);
    if (updated != null) {
      final TodayCollectionWorkflowState current = await future;
      await ref
          .read(routeOrderRepositoryProvider)
          .recordCompletion(
            collectorId: current.collectorId,
            customerId: customerId,
            date: DateTime.now(),
          );
    }
    return updated;
  }

  String _collectorId() {
    final session = ref.read(authenticationControllerProvider).value;
    if (session == null) {
      throw StateError('An authenticated collector is required.');
    }
    return session.user.id;
  }
}
