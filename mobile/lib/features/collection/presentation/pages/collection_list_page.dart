import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/collection/domain/entities/payment_input.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_action_controller.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_list_controller.dart';
import 'package:vasool_os/features/collection/presentation/widgets/collection_card.dart';
import 'package:vasool_os/features/collection/presentation/widgets/collection_filter_sheet.dart';
import 'package:vasool_os/features/collection/presentation/widgets/collection_states.dart';
import 'package:vasool_os/features/collection/presentation/widgets/offline_banner.dart';
import 'package:vasool_os/features/collection/presentation/widgets/outstanding_amount_card.dart';
import 'package:vasool_os/features/collection/presentation/widgets/quick_payment_button.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_details_controller.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CollectionListPage extends ConsumerStatefulWidget {
  const CollectionListPage({
    required this.kind,
    required this.title,
    this.showNavigationActions = false,
    super.key,
  });

  final CollectionListKind kind;
  final bool showNavigationActions;
  final String title;

  @override
  ConsumerState<CollectionListPage> createState() => _CollectionListPageState();
}

class _CollectionListPageState extends ConsumerState<CollectionListPage> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = collectionListControllerProvider(widget.kind);
    final AsyncValue<CollectionListState> value = ref.watch(provider);
    return Scaffold(
      appBar: VasoolAppBar(
        title: widget.title,
        actions: <Widget>[
          if (widget.showNavigationActions)
            PopupMenuButton<String>(
              tooltip: 'Collection views',
              onSelected: context.push,
              itemBuilder: (_) => const <PopupMenuEntry<String>>[
                PopupMenuItem(
                  value: AppRoutes.pendingCollections,
                  child: Text('Pending'),
                ),
                PopupMenuItem(
                  value: AppRoutes.collectionHistory,
                  child: Text('History'),
                ),
                PopupMenuItem(
                  value: AppRoutes.collectionCalendar,
                  child: Text('Calendar'),
                ),
                PopupMenuItem(
                  value: AppRoutes.collectionOfflineQueue,
                  child: Text('Offline queue'),
                ),
              ],
            ),
          IconButton(
            tooltip: 'Filter and sort',
            onPressed: () => _showFilters(provider),
            icon: Badge(
              isLabelVisible: value.value?.query.filter.isActive ?? false,
              child: const Icon(Icons.filter_list),
            ),
          ),
        ],
      ),
      body: value.when(
        loading: () => const CollectionLoadingSkeleton(),
        error: (Object error, StackTrace stack) => AppErrorState(
          title: 'Collections unavailable',
          message: _message(error),
          retryLabel: 'Retry',
          onRetry: () => ref.invalidate(provider),
        ),
        data: (CollectionListState state) => _body(provider, state),
      ),
    );
  }

  Widget _body(
    AsyncNotifierProvider<CollectionListController, CollectionListState>
    provider,
    CollectionListState state,
  ) {
    final totals = state.totals;
    final currency = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => currency.format(minor / 100, locale: locale);
    return Column(
      children: <Widget>[
        if (widget.kind == CollectionListKind.offline && state.items.isNotEmpty)
          OfflineBanner(pendingCount: state.items.length),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: AppSearchBar(
            controller: _search,
            hintText: 'Search customer or collection ID',
            onChanged: ref.read(provider.notifier).search,
            onClear: _search.text.isEmpty
                ? null
                : () {
                    _search.clear();
                    unawaited(ref.read(provider.notifier).clearSearch());
                    setState(() {});
                  },
          ),
        ),
        if (totals != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: OutstandingAmountCard(
              due: money(totals.dueAmountMinor),
              paid: money(totals.paidAmountMinor),
              remaining: money(totals.outstandingAmountMinor),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: state.items.isEmpty
              ? state.hasSearch || state.query.filter.isActive
                    ? CollectionNoResults(
                        onClear: () {
                          _search.clear();
                          unawaited(ref.read(provider.notifier).clearSearch());
                        },
                      )
                    : const CollectionEmptyState()
              : RefreshIndicator(
                  onRefresh: ref.read(provider.notifier).refresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      96,
                    ),
                    itemCount: state.items.length + (state.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (BuildContext context, int index) {
                      if (index == state.items.length) {
                        return Center(
                          child: TextButton(
                            onPressed: state.isLoadingMore
                                ? null
                                : ref.read(provider.notifier).loadMore,
                            child: Text(
                              state.isLoadingMore ? 'Loading…' : 'Load more',
                            ),
                          ),
                        );
                      }
                      return _CollectionRow(collection: state.items[index]);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _showFilters(
    AsyncNotifierProvider<CollectionListController, CollectionListState>
    provider,
  ) async {
    final CollectionListState? current = ref.read(provider).value;
    if (current == null) return;
    final (CollectionFilter, CollectionSort)? result =
        await showAppBottomSheet<(CollectionFilter, CollectionSort)>(
          context: context,
          child: CollectionFilterSheet(
            initialFilter: current.query.filter,
            initialSort: current.query.sort,
          ),
        );
    if (result != null) {
      await ref.read(provider.notifier).applyFilter(result.$1, sort: result.$2);
    }
  }

  String _message(Object error) =>
      error.toString().replaceFirst(RegExp(r'^[^:]+: '), '');
}

class _CollectionRow extends ConsumerWidget {
  const _CollectionRow({required this.collection});

  final Collection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerDetailsProvider(collection.customerId));
    final currency = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => currency.format(minor / 100, locale: locale);
    return CollectionCard(
      collection: collection,
      customerName: customer.value?.fullName ?? 'Customer',
      dueAmount: money(collection.dueAmountMinor),
      remainingAmount: money(collection.remainingAmountMinor),
      onTap: () => context.push(AppRoutes.collectionDetails(collection.id)),
      trailing: collection.isActionable
          ? QuickPaymentButton(onPressed: () => _quickPay(context, ref))
          : collection.syncStatus == CollectionSyncStatus.failed
          ? IconButton(
              tooltip: 'Retry sync',
              onPressed: () => ref
                  .read(collectionActionControllerProvider.notifier)
                  .retry(collection.id),
              icon: const Icon(Icons.sync_problem),
            )
          : null,
    );
  }

  Future<void> _quickPay(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showConfirmationDialog(
      context: context,
      title: 'Mark as fully paid?',
      message: 'Record the full remaining amount as a cash payment.',
      confirmLabel: 'Mark paid',
      cancelLabel: 'Cancel',
    );
    if (!confirmed) return;
    final Collection? updated = await ref
        .read(collectionActionControllerProvider.notifier)
        .record(
          collection.id,
          PaymentInput(
            amountMinor: collection.remainingAmountMinor,
            paymentMethod: PaymentMethod.cash,
            paymentDate: DateTime.now(),
          ),
        );
    if (context.mounted) {
      showAppSnackBar(
        context,
        message: updated == null
            ? 'Payment could not be recorded'
            : 'Payment recorded offline',
        isError: updated == null,
      );
    }
  }
}
