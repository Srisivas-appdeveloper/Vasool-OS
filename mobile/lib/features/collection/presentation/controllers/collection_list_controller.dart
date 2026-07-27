import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_calendar_controller.dart';
import 'package:vasool_os/features/collection/presentation/providers/collection_providers.dart';

enum CollectionListKind {
  today,
  pending,
  history,
  calendar,
  offline,
  todayPending,
  todayCollected,
  todaySkipped,
}

bool _isTodayScoped(CollectionListKind kind) =>
    kind == CollectionListKind.today ||
    kind == CollectionListKind.calendar ||
    kind == CollectionListKind.todayPending ||
    kind == CollectionListKind.todayCollected ||
    kind == CollectionListKind.todaySkipped;

final collectionListControllerProvider =
    AsyncNotifierProvider.family<
      CollectionListController,
      CollectionListState,
      CollectionListKind
    >((CollectionListKind kind) => CollectionListController(kind));

final class CollectionListState extends Equatable {
  const CollectionListState({
    this.items = const <Collection>[],
    this.query = const CollectionQuery(),
    this.total = 0,
    this.totals,
    this.isLoadingMore = false,
  });

  final bool isLoadingMore;
  final List<Collection> items;
  final CollectionQuery query;
  final int total;
  final CollectionTotals? totals;

  bool get hasMore => items.length < total;
  bool get hasSearch => query.searchTerm.trim().isNotEmpty;

  CollectionListState copyWith({
    bool? isLoadingMore,
    List<Collection>? items,
    CollectionQuery? query,
    int? total,
    CollectionTotals? totals,
  }) => CollectionListState(
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    items: items ?? this.items,
    query: query ?? this.query,
    total: total ?? this.total,
    totals: totals ?? this.totals,
  );

  @override
  List<Object?> get props => <Object?>[
    isLoadingMore,
    items,
    query,
    total,
    totals,
  ];
}

final class CollectionListController
    extends AsyncNotifier<CollectionListState> {
  CollectionListController(this.kind);

  final CollectionListKind kind;
  Timer? _searchDebounce;

  @override
  Future<CollectionListState> build() async {
    ref.onDispose(() => _searchDebounce?.cancel());
    final CollectionQuery query = _initialQuery();
    if (_isTodayScoped(kind)) {
      await ref.read(ensureScheduledCollectionsProvider).call(query.startDate!);
    }
    return _load(query);
  }

  Future<void> applyFilter(CollectionFilter filter, {CollectionSort? sort}) =>
      _reload(
        (state.value?.query ?? _initialQuery()).copyWith(
          filter: filter,
          sort: sort,
          page: 1,
        ),
      );

  Future<void> clearSearch() => search('', immediate: true);

  Future<void> loadMore() async {
    final CollectionListState? current = state.value;
    if (current == null || current.isLoadingMore || !current.hasMore) {
      return;
    }
    state = AsyncData<CollectionListState>(
      current.copyWith(isLoadingMore: true),
    );
    try {
      final CollectionQuery nextQuery = current.query.copyWith(
        page: current.query.page + 1,
      );
      final CollectionPage next = await ref
          .read(getCollectionsProvider)
          .call(nextQuery);
      state = AsyncData<CollectionListState>(
        current.copyWith(
          items: <Collection>[...current.items, ...next.items],
          query: nextQuery,
          total: next.total,
          isLoadingMore: false,
        ),
      );
    } on Object catch (error, stackTrace) {
      state = AsyncError<CollectionListState>(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    final CollectionQuery query = (state.value?.query ?? _initialQuery())
        .copyWith(page: 1);
    if (_isTodayScoped(kind)) {
      await ref.read(ensureScheduledCollectionsProvider).call(query.startDate!);
    }
    await _reload(query);
  }

  Future<void> search(String value, {bool immediate = false}) async {
    _searchDebounce?.cancel();
    Future<void> action() => _reload(
      (state.value?.query ?? _initialQuery()).copyWith(
        searchTerm: value,
        page: 1,
      ),
    );
    if (immediate) {
      await action();
      return;
    }
    _searchDebounce = Timer(
      const Duration(milliseconds: 250),
      () => unawaited(action()),
    );
  }

  CollectionQuery _initialQuery() {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime.utc(now.year, now.month, now.day);
    return switch (kind) {
      CollectionListKind.today => CollectionQuery(
        startDate: today,
        endDate: today,
      ),
      CollectionListKind.pending => const CollectionQuery(
        filter: CollectionFilter(
          statuses: <PaymentStatus>{
            PaymentStatus.pending,
            PaymentStatus.partial,
            PaymentStatus.missed,
          },
        ),
      ),
      CollectionListKind.history => const CollectionQuery(
        sort: CollectionSort.scheduledDescending,
      ),
      CollectionListKind.calendar => CollectionQuery(
        startDate: ref.watch(collectionCalendarDateProvider),
        endDate: ref.watch(collectionCalendarDateProvider),
      ),
      CollectionListKind.offline => const CollectionQuery(
        filter: CollectionFilter(
          syncStatuses: <CollectionSyncStatus>{
            CollectionSyncStatus.pending,
            CollectionSyncStatus.failed,
          },
        ),
        sort: CollectionSort.scheduledDescending,
      ),
      CollectionListKind.todayPending => CollectionQuery(
        startDate: today,
        endDate: today,
        filter: const CollectionFilter(
          statuses: <PaymentStatus>{PaymentStatus.pending, PaymentStatus.partial},
        ),
      ),
      CollectionListKind.todayCollected => CollectionQuery(
        startDate: today,
        endDate: today,
        filter: const CollectionFilter(statuses: <PaymentStatus>{PaymentStatus.paid}),
      ),
      CollectionListKind.todaySkipped => CollectionQuery(
        startDate: today,
        endDate: today,
        filter: const CollectionFilter(statuses: <PaymentStatus>{PaymentStatus.missed}),
      ),
    };
  }

  Future<CollectionListState> _load(CollectionQuery query) async {
    final CollectionPage page = await ref
        .read(getCollectionsProvider)
        .call(query);
    final DateTime start = query.startDate ?? DateTime.utc(2000);
    final DateTime end = query.endDate ?? DateTime.utc(2100);
    final CollectionTotals totals = await ref
        .read(getCollectionTotalsProvider)
        .call(startDate: start, endDate: end);
    return CollectionListState(
      items: page.items,
      query: query,
      total: page.total,
      totals: totals,
    );
  }

  Future<void> _reload(CollectionQuery query) async {
    state = const AsyncLoading<CollectionListState>();
    state = await AsyncValue.guard<CollectionListState>(() => _load(query));
  }
}
