import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/collection/domain/entities/route_sort_mode.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_list_controller.dart';
import 'package:vasool_os/features/collection/presentation/controllers/today_collection_workflow_controller.dart';
import 'package:vasool_os/features/collection/presentation/widgets/collection_customer_card.dart';
import 'package:vasool_os/features/collection/presentation/widgets/collection_progress_bar.dart';
import 'package:vasool_os/features/collection/presentation/widgets/collection_states.dart';
import 'package:vasool_os/features/collection/presentation/widgets/quick_collect_sheet.dart';
import 'package:vasool_os/features/collection/presentation/widgets/skip_reason_dialog.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_details_controller.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_avatar.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class TodayCollectionsPage extends ConsumerStatefulWidget {
  const TodayCollectionsPage({super.key});

  @override
  ConsumerState<TodayCollectionsPage> createState() =>
      _TodayCollectionsPageState();
}

class _TodayCollectionsPageState extends ConsumerState<TodayCollectionsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final AsyncValue<CollectionListState> pending = ref.watch(
      collectionListControllerProvider(CollectionListKind.todayPending),
    );
    final AsyncValue<CollectionListState> collected = ref.watch(
      collectionListControllerProvider(CollectionListKind.todayCollected),
    );
    final AsyncValue<CollectionListState> skipped = ref.watch(
      collectionListControllerProvider(CollectionListKind.todaySkipped),
    );
    final AsyncValue<CollectionListState> today = ref.watch(
      collectionListControllerProvider(CollectionListKind.today),
    );
    final int pendingCount = pending.value?.total ?? 0;
    final int collectedCount = collected.value?.total ?? 0;
    final int skippedCount = skipped.value?.total ?? 0;
    final CollectionTotals? todayTotals = today.value?.totals;
    final currency = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(double majorUnits) => currency.format(majorUnits, locale: locale);

    return Scaffold(
      appBar: VasoolAppBar(
        title: strings.todayCollections,
        actions: <Widget>[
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
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: <Widget>[
            Tab(text: '${strings.pendingTab} ($pendingCount)'),
            Tab(text: '${strings.collectedTab} ($collectedCount)'),
            Tab(text: '${strings.skippedTab} ($skippedCount)'),
          ],
        ),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: CollectionProgressBar(
              completed: collectedCount,
              total: pendingCount + collectedCount + skippedCount,
              collectedAmountMinor: todayTotals?.paidAmountMinor,
              pendingAmountMinor: todayTotals?.outstandingAmountMinor,
              money: money,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: _SortModeSelector(),
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: AppSearchBar(
              controller: _search,
              hintText: strings.searchCustomerOrCollectionId,
              onChanged: (String value) {
                for (final CollectionListKind kind in const <CollectionListKind>[
                  CollectionListKind.todayPending,
                  CollectionListKind.todayCollected,
                  CollectionListKind.todaySkipped,
                ]) {
                  unawaited(
                    ref
                        .read(collectionListControllerProvider(kind).notifier)
                        .search(value),
                  );
                }
              },
              onClear: _search.text.isEmpty
                  ? null
                  : () => setState(_search.clear),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const <Widget>[
                _PendingTab(),
                _CollectedTab(),
                _SkippedTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SortModeSelector extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final workflow = ref.watch(todayCollectionWorkflowControllerProvider);
    final RouteSortMode mode = workflow.value?.sortMode ?? RouteSortMode.manual;
    final bool isLocating = workflow.value?.isLocating ?? false;

    return Row(
      children: <Widget>[
        Expanded(
          child: SegmentedButton<RouteSortMode>(
            segments: <ButtonSegment<RouteSortMode>>[
              ButtonSegment<RouteSortMode>(
                value: RouteSortMode.manual,
                label: Text(strings.sortManual),
              ),
              ButtonSegment<RouteSortMode>(
                value: RouteSortMode.nearest,
                label: Text(strings.sortNearest),
              ),
              ButtonSegment<RouteSortMode>(
                value: RouteSortMode.learned,
                label: Text(strings.sortLearned),
              ),
            ],
            selected: <RouteSortMode>{mode},
            onSelectionChanged: (Set<RouteSortMode> selection) => ref
                .read(todayCollectionWorkflowControllerProvider.notifier)
                .setSortMode(selection.first),
          ),
        ),
        if (mode == RouteSortMode.nearest)
          IconButton(
            tooltip: strings.enableLocationForNearestSort,
            icon: isLocating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            onPressed: isLocating
                ? null
                : () => ref
                      .read(todayCollectionWorkflowControllerProvider.notifier)
                      .refreshLocation(),
          ),
      ],
    );
  }
}

class _PendingTab extends ConsumerWidget {
  const _PendingTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final workflow = ref.watch(todayCollectionWorkflowControllerProvider);
    final RouteSortMode mode = workflow.value?.sortMode ?? RouteSortMode.manual;
    final ranked = ref.watch(rankedTodayPendingProvider);

    return ranked.when(
      loading: () => const CollectionLoadingSkeleton(),
      error: (Object error, StackTrace stack) => AppErrorState(
        title: strings.unexpectedError,
        message: error.toString(),
        retryLabel: strings.retry,
        onRetry: () => ref.invalidate(rankedTodayPendingProvider),
      ),
      data: (List<Collection> items) {
        if (items.isEmpty) {
          return AppEmptyState(
            icon: Icons.celebration_outlined,
            title: strings.allDoneForToday,
            message: strings.allDoneForTodayMessage,
          );
        }
        final Widget list = mode == RouteSortMode.manual
            ? ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  96,
                ),
                itemCount: items.length,
                onReorderItem: (int index, int newIndex) {
                  final List<String> ids = items
                      .map((Collection item) => item.customerId)
                      .toList();
                  final String moved = ids.removeAt(index);
                  ids.insert(newIndex, moved);
                  unawaited(
                    ref
                        .read(todayCollectionWorkflowControllerProvider.notifier)
                        .reorderManually(ids),
                  );
                },
                itemBuilder: (BuildContext context, int index) => KeyedSubtree(
                  key: ValueKey<String>(items[index].id),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _PendingCard(collection: items[index]),
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  96,
                ),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (BuildContext context, int index) =>
                    _PendingCard(collection: items[index]),
              );
        return list;
      },
    );
  }
}

class _PendingCard extends ConsumerWidget {
  const _PendingCard({required this.collection});

  final Collection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerValue = ref.watch(
      customerDetailsProvider(collection.customerId),
    );
    final currency = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => currency.format(minor / 100, locale: locale);

    return customerValue.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (Customer? customer) {
        if (customer == null) {
          return const SizedBox.shrink();
        }
        return CollectionCustomerCard(
          collection: collection,
          customer: customer,
          dueAmount: money(collection.dueAmountMinor),
          remainingAmount: money(collection.remainingAmountMinor),
          onTap: () => context.push(AppRoutes.collectionDetails(collection.id)),
          onCollect: () => _collect(context, ref, collection, customer),
          onSkip: () => _skip(context, ref, collection, customer),
        );
      },
    );
  }

  Future<void> _collect(
    BuildContext context,
    WidgetRef ref,
    Collection collection,
    Customer customer,
  ) async {
    final strings = AppLocalizations.of(context);
    final Collection? updated = await showQuickCollectSheet(
      context: context,
      collection: collection,
      customer: customer,
    );
    if (updated == null || !context.mounted) {
      return;
    }
    final int amountCollected =
        updated.paidAmountMinor - collection.paidAmountMinor;
    final currency = ref.read(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    await showPaymentSuccessDialog(
      context: context,
      title: strings.paymentRecorded,
      amountFormatted: currency.format(amountCollected / 100, locale: locale),
      confirmLabel: strings.confirm,
    );
    if (!context.mounted) {
      return;
    }
    await _openNext(context, ref);
  }

  Future<void> _skip(
    BuildContext context,
    WidgetRef ref,
    Collection collection,
    Customer customer,
  ) async {
    final strings = AppLocalizations.of(context);
    final (CollectionSkipReason, String)? result = await showSkipReasonDialog(
      context: context,
    );
    if (result == null || !context.mounted) {
      return;
    }
    final Collection? updated = await ref
        .read(todayCollectionWorkflowControllerProvider.notifier)
        .skip(
          collection.id,
          customer.id,
          reason: result.$1,
          notes: result.$2,
        );
    if (!context.mounted) {
      return;
    }
    showAppSnackBar(
      context,
      message: updated == null ? strings.unexpectedError : strings.collectionSkipped,
      isError: updated == null,
    );
  }

  Future<void> _openNext(BuildContext context, WidgetRef ref) async {
    final List<Collection> ranked = await ref.read(
      rankedTodayPendingProvider.future,
    );
    if (ranked.isEmpty || !context.mounted) {
      return;
    }
    final Collection next = ranked.first;
    final Customer? nextCustomer = await ref.read(
      customerDetailsProvider(next.customerId).future,
    );
    if (nextCustomer == null || !context.mounted) {
      return;
    }
    await _collect(context, ref, next, nextCustomer);
  }
}

class _CollectedTab extends ConsumerWidget {
  const _CollectedTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final AsyncValue<CollectionListState> value = ref.watch(
      collectionListControllerProvider(CollectionListKind.todayCollected),
    );
    return value.when(
      loading: () => const CollectionLoadingSkeleton(),
      error: (Object error, StackTrace stack) => AppErrorState(
        title: strings.unexpectedError,
        message: error.toString(),
        retryLabel: strings.retry,
        onRetry: () => ref.invalidate(
          collectionListControllerProvider(CollectionListKind.todayCollected),
        ),
      ),
      data: (CollectionListState state) => state.items.isEmpty
          ? const CollectionEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                96,
              ),
              itemCount: state.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (BuildContext context, int index) =>
                  _CollectedRow(collection: state.items[index]),
            ),
    );
  }
}

class _CollectedRow extends ConsumerWidget {
  const _CollectedRow({required this.collection});

  final Collection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final customerValue = ref.watch(
      customerDetailsProvider(collection.customerId),
    );
    final currency = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final String amount = currency.format(
      collection.paidAmountMinor / 100,
      locale: locale,
    );
    final String? time = collection.paymentDate == null
        ? null
        : TimeOfDay.fromDateTime(collection.paymentDate!.toLocal()).format(context);

    return AppCard(
      onTap: () => context.push(AppRoutes.collectionDetails(collection.id)),
      child: Row(
        children: <Widget>[
          CustomerAvatar(
            name: customerValue.value?.fullName ?? strings.customers,
            photoPath: customerValue.value?.photoPath,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  customerValue.value?.fullName ?? strings.customers,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  <String>[
                    ?time,
                    _methodLabel(collection.paymentMethod, strings),
                    strings.collectorFilterLabel,
                  ].join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.collected,
            ),
          ),
        ],
      ),
    );
  }

  String _methodLabel(PaymentMethod method, AppLocalizations strings) =>
      switch (method) {
        PaymentMethod.cash => strings.cash,
        PaymentMethod.upi => strings.upi,
        PaymentMethod.bankTransfer => strings.bankTransfer,
        PaymentMethod.card => strings.cheque,
        PaymentMethod.other => strings.none,
      };
}

class _SkippedTab extends ConsumerWidget {
  const _SkippedTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final AsyncValue<CollectionListState> value = ref.watch(
      collectionListControllerProvider(CollectionListKind.todaySkipped),
    );
    return value.when(
      loading: () => const CollectionLoadingSkeleton(),
      error: (Object error, StackTrace stack) => AppErrorState(
        title: strings.unexpectedError,
        message: error.toString(),
        retryLabel: strings.retry,
        onRetry: () => ref.invalidate(
          collectionListControllerProvider(CollectionListKind.todaySkipped),
        ),
      ),
      data: (CollectionListState state) => state.items.isEmpty
          ? const CollectionEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                96,
              ),
              itemCount: state.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (BuildContext context, int index) =>
                  _SkippedRow(collection: state.items[index]),
            ),
    );
  }
}

class _SkippedRow extends ConsumerWidget {
  const _SkippedRow({required this.collection});

  final Collection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final customerValue = ref.watch(
      customerDetailsProvider(collection.customerId),
    );
    final String time = TimeOfDay.fromDateTime(
      collection.updatedAt.toLocal(),
    ).format(context);

    return AppCard(
      child: Row(
        children: <Widget>[
          CustomerAvatar(
            name: customerValue.value?.fullName ?? strings.customers,
            photoPath: customerValue.value?.photoPath,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  customerValue.value?.fullName ?? strings.customers,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  <String>[
                    if (collection.skipReason != null)
                      _reasonLabel(collection.skipReason!, strings),
                    time,
                  ].join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (collection.notes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      collection.notes,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _retry(context, ref),
            child: Text(strings.retryCollection),
          ),
        ],
      ),
    );
  }

  Future<void> _retry(BuildContext context, WidgetRef ref) async {
    final Customer? customer = await ref.read(
      customerDetailsProvider(collection.customerId).future,
    );
    if (customer == null || !context.mounted) {
      return;
    }
    final Collection? updated = await showQuickCollectSheet(
      context: context,
      collection: collection,
      customer: customer,
    );
    if (updated != null && context.mounted) {
      final strings = AppLocalizations.of(context);
      final int amountCollected =
          updated.paidAmountMinor - collection.paidAmountMinor;
      final currency = ref.read(currencyFormatterProvider);
      final String locale = Localizations.localeOf(context).toLanguageTag();
      await showPaymentSuccessDialog(
        context: context,
        title: strings.paymentRecorded,
        amountFormatted: currency.format(amountCollected / 100, locale: locale),
        confirmLabel: strings.confirm,
      );
    }
  }

  String _reasonLabel(CollectionSkipReason reason, AppLocalizations strings) =>
      switch (reason) {
        CollectionSkipReason.shopClosed => strings.skipReasonShopClosed,
        CollectionSkipReason.customerNotAvailable =>
          strings.skipReasonCustomerNotAvailable,
        CollectionSkipReason.willPayLater => strings.skipReasonWillPayLater,
        CollectionSkipReason.phoneSwitchedOff =>
          strings.skipReasonPhoneSwitchedOff,
        CollectionSkipReason.requestedEveningVisit =>
          strings.skipReasonRequestedEveningVisit,
      };
}
