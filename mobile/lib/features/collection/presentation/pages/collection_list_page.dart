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
import 'package:vasool_os/features/collection/presentation/widgets/collection_filter_sheet.dart';
import 'package:vasool_os/features/collection/presentation/widgets/collection_states.dart';
import 'package:vasool_os/features/collection/presentation/widgets/offline_banner.dart';
import 'package:vasool_os/features/collection/presentation/widgets/outstanding_amount_card.dart';
import 'package:vasool_os/features/collection/presentation/widgets/quick_payment_button.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_details_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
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
    final strings = AppLocalizations.of(context);
    final provider = collectionListControllerProvider(widget.kind);
    final AsyncValue<CollectionListState> value = ref.watch(provider);
    return Scaffold(
      appBar: VasoolAppBar(
        title: widget.title,
        actions: <Widget>[
          if (widget.showNavigationActions)
            PopupMenuButton<String>(
              tooltip: strings.collections,
              onSelected: context.push,
              itemBuilder: (_) => <PopupMenuEntry<String>>[
                PopupMenuItem(
                  value: AppRoutes.pendingCollections,
                  child: Text(strings.pending),
                ),
                PopupMenuItem(
                  value: AppRoutes.collectionHistory,
                  child: Text(strings.paymentHistory),
                ),
                PopupMenuItem(
                  value: AppRoutes.collectionCalendar,
                  child: Text(strings.collectionCalendar),
                ),
                PopupMenuItem(
                  value: AppRoutes.collectionOfflineQueue,
                  child: Text(strings.offlineQueue),
                ),
              ],
            ),
          IconButton(
            tooltip: strings.filterCollections,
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
          title: strings.noCollectionsYet,
          message: _message(error),
          retryLabel: strings.retry,
          onRetry: () => ref.invalidate(provider),
        ),
        data: (CollectionListState state) => _body(provider, state, strings),
      ),
    );
  }

  Widget _body(
    AsyncNotifierProvider<CollectionListController, CollectionListState>
    provider,
    CollectionListState state,
    AppLocalizations strings,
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
            hintText: strings.searchCustomerOrCollectionId,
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
                              state.isLoadingMore ? strings.loadingCustomers : strings.loadMore,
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
    final strings = AppLocalizations.of(context);
    final customer = ref.watch(customerDetailsProvider(collection.customerId));
    final currency = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => currency.format(minor / 100, locale: locale);
    return AppCollectionCard(
      title: customer.value?.fullName ?? strings.customers,
      amount: money(collection.dueAmountMinor),
      status: _statusLabel(collection.status, strings),
      subtitle: collection.collectionCode,
      onTap: () => context.push(AppRoutes.collectionDetails(collection.id)),
      trailing: collection.isActionable
          ? QuickPaymentButton(onPressed: () => _quickPay(context, ref))
          : collection.syncStatus == CollectionSyncStatus.failed
          ? IconButton(
              tooltip: strings.retry,
              onPressed: () => ref
                  .read(collectionActionControllerProvider.notifier)
                  .retry(collection.id),
              icon: const Icon(Icons.sync_problem),
            )
          : null,
    );
  }

  String _statusLabel(PaymentStatus status, AppLocalizations strings) => switch (status) {
    PaymentStatus.paid => strings.paid,
    PaymentStatus.partial => strings.partial,
    PaymentStatus.missed => strings.missedCollections,
    PaymentStatus.cancelled => strings.cancel,
    PaymentStatus.pending => strings.pending,
  };

  Future<void> _quickPay(BuildContext context, WidgetRef ref) async {
    final strings = AppLocalizations.of(context);
    final bool confirmed = await showConfirmationDialog(
      context: context,
      title: strings.recordPayment,
      message: strings.paymentEntry,
      confirmLabel: strings.confirm,
      cancelLabel: strings.cancel,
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
            ? strings.unexpectedError
            : strings.paymentRecorded,
        isError: updated == null,
      );
    }
  }
}
