import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_invalidator.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';

final AsyncNotifierProvider<CustomerListController, CustomerListState>
customerListControllerProvider =
    AsyncNotifierProvider<CustomerListController, CustomerListState>(
      CustomerListController.new,
    );

final class CustomerListState extends Equatable {
  const CustomerListState({
    this.items = const <Customer>[],
    this.query = const CustomerQuery(),
    this.total = 0,
    this.isLoadingMore = false,
  });

  final bool isLoadingMore;
  final List<Customer> items;
  final CustomerQuery query;
  final int total;

  bool get hasMore => items.length < total;
  bool get hasSearch => query.searchTerm.trim().isNotEmpty;

  CustomerListState copyWith({
    bool? isLoadingMore,
    List<Customer>? items,
    CustomerQuery? query,
    int? total,
  }) => CustomerListState(
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    items: items ?? this.items,
    query: query ?? this.query,
    total: total ?? this.total,
  );

  @override
  List<Object?> get props => <Object?>[isLoadingMore, items, query, total];
}

final class CustomerListController extends AsyncNotifier<CustomerListState> {
  Timer? _searchDebounce;

  @override
  Future<CustomerListState> build() async {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _load(const CustomerQuery());
  }

  Future<void> applyFilter(CustomerFilter filter) => _reload(
    (state.value?.query ?? const CustomerQuery()).copyWith(
      filter: filter,
      page: 1,
    ),
  );

  Future<void> clearSearch() => search('', immediate: true);

  Future<void> delete(String customerId) async {
    await ref.read(deleteCustomerProvider).call(customerId);
    ref.read(appInvalidatorProvider).invalidateCustomers(customerId: customerId);
  }

  Future<void> archive(String customerId) async {
    await ref.read(archiveCustomerProvider).call(customerId);
    ref.read(appInvalidatorProvider).invalidateCustomers(customerId: customerId);
  }

  Future<void> cascadeDelete(String customerId) async {
    await ref.read(cascadeDeleteCustomerProvider).call(customerId);
    ref.read(appInvalidatorProvider).invalidateCustomers(customerId: customerId);
  }

  Future<void> restore(String customerId) async {
    await ref.read(restoreCustomerProvider).call(customerId);
    ref.read(appInvalidatorProvider).invalidateCustomers(customerId: customerId);
  }

  Future<void> loadMore() async {
    final CustomerListState? current = state.value;
    if (current == null || current.isLoadingMore || !current.hasMore) {
      return;
    }
    state = AsyncData<CustomerListState>(current.copyWith(isLoadingMore: true));
    try {
      final CustomerQuery nextQuery = current.query.copyWith(
        page: current.query.page + 1,
      );
      final CustomerPage next = await ref
          .read(getCustomersProvider)
          .call(nextQuery);
      state = AsyncData<CustomerListState>(
        current.copyWith(
          items: <Customer>[...current.items, ...next.items],
          query: nextQuery,
          total: next.total,
          isLoadingMore: false,
        ),
      );
    } on Object catch (error, stackTrace) {
      state = AsyncError<CustomerListState>(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    final CustomerQuery query = (state.value?.query ?? const CustomerQuery())
        .copyWith(page: 1);
    await _reload(query);
  }

  Future<void> search(String value, {bool immediate = false}) async {
    _searchDebounce?.cancel();
    Future<void> action() => _reload(
      (state.value?.query ?? const CustomerQuery()).copyWith(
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

  Future<CustomerListState> _load(CustomerQuery query) async {
    final CustomerPage page = await ref.read(getCustomersProvider).call(query);
    return CustomerListState(
      items: page.items,
      query: query,
      total: page.total,
    );
  }

  Future<void> _reload(CustomerQuery query) async {
    state = const AsyncLoading<CustomerListState>();
    state = await AsyncValue.guard<CustomerListState>(() => _load(query));
  }
}
