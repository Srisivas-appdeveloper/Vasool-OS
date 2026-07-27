import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_query.dart';
import 'package:vasool_os/features/users/presentation/providers/business_user_providers.dart';

final AsyncNotifierProvider<BusinessUserListController, BusinessUserListState>
businessUserListControllerProvider =
    AsyncNotifierProvider<BusinessUserListController, BusinessUserListState>(
      BusinessUserListController.new,
    );

final class BusinessUserListState extends Equatable {
  const BusinessUserListState({
    this.items = const <BusinessUser>[],
    this.query = const BusinessUserQuery(),
    this.total = 0,
    this.isLoadingMore = false,
  });

  final bool isLoadingMore;
  final List<BusinessUser> items;
  final BusinessUserQuery query;
  final int total;

  bool get hasMore => items.length < total;
  bool get hasSearch => query.searchTerm.trim().isNotEmpty;

  BusinessUserListState copyWith({
    bool? isLoadingMore,
    List<BusinessUser>? items,
    BusinessUserQuery? query,
    int? total,
  }) => BusinessUserListState(
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    items: items ?? this.items,
    query: query ?? this.query,
    total: total ?? this.total,
  );

  @override
  List<Object?> get props => <Object?>[isLoadingMore, items, query, total];
}

final class BusinessUserListController
    extends AsyncNotifier<BusinessUserListState> {
  Timer? _searchDebounce;

  @override
  Future<BusinessUserListState> build() async {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _load(const BusinessUserQuery());
  }

  Future<void> applyFilter(BusinessUserFilter filter) => _reload(
    (state.value?.query ?? const BusinessUserQuery()).copyWith(
      filter: filter,
      page: 1,
    ),
  );

  Future<void> clearSearch() => search('', immediate: true);

  Future<void> loadMore() async {
    final BusinessUserListState? current = state.value;
    if (current == null || current.isLoadingMore || !current.hasMore) {
      return;
    }
    state = AsyncData<BusinessUserListState>(
      current.copyWith(isLoadingMore: true),
    );
    try {
      final BusinessUserQuery nextQuery = current.query.copyWith(
        page: current.query.page + 1,
      );
      final BusinessUserPage next = await ref
          .read(getUsersProvider)
          .call(nextQuery);
      state = AsyncData<BusinessUserListState>(
        current.copyWith(
          items: <BusinessUser>[...current.items, ...next.items],
          query: nextQuery,
          total: next.total,
          isLoadingMore: false,
        ),
      );
    } on Object catch (error, stackTrace) {
      state = AsyncError<BusinessUserListState>(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    final BusinessUserQuery query =
        (state.value?.query ?? const BusinessUserQuery()).copyWith(page: 1);
    await _reload(query);
  }

  Future<void> search(String value, {bool immediate = false}) async {
    _searchDebounce?.cancel();
    Future<void> action() => _reload(
      (state.value?.query ?? const BusinessUserQuery()).copyWith(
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

  Future<BusinessUserListState> _load(BusinessUserQuery query) async {
    final BusinessUserPage page = await ref.read(getUsersProvider).call(query);
    return BusinessUserListState(
      items: page.items,
      query: query,
      total: page.total,
    );
  }

  Future<void> _reload(BusinessUserQuery query) async {
    state = const AsyncLoading<BusinessUserListState>();
    state = await AsyncValue.guard<BusinessUserListState>(() => _load(query));
  }
}
