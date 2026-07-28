import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/constants/app_constants.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/core/utils/currency_formatter.dart';
import 'package:vasool_os/features/authentication/presentation/widgets/logout_button.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_list_controller.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_card.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_filter_sheet.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_states.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CustomerListPage extends ConsumerWidget {
  const CustomerListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<CustomerListState> customers = ref.watch(
      customerListControllerProvider,
    );
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: VasoolAppBar(
        title: l10n.customers,
        actions: <Widget>[
          IconButton(
            tooltip: l10n.searchCustomers,
            onPressed: () => context.push(AppRoutes.customerSearch),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: l10n.filterCustomers,
            onPressed: () => _showFilters(context, ref),
            icon: Badge(
              isLabelVisible: customers.value?.query.filter.isActive ?? false,
              child: const Icon(Icons.filter_list),
            ),
          ),
          IconButton(
            tooltip: l10n.addCustomer,
            onPressed: () => context.push(AppRoutes.customerAdd),
            icon: const Icon(Icons.person_add_alt_1),
          ),
          IconButton(
            tooltip: l10n.archivedCustomers,
            onPressed: () => context.push(AppRoutes.archivedCustomers),
            icon: const Icon(Icons.archive_outlined),
          ),
          const LogoutButton(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.customerAdd),
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(l10n.addCustomer),
      ),
      body: customers.when(
        loading: () => const CustomerLoadingSkeleton(),
        error: (Object error, StackTrace stackTrace) => AppErrorState(
          title: l10n.unexpectedError,
          message: l10n.customersLoadError,
          retryLabel: l10n.retry,
          onRetry: () => ref.invalidate(customerListControllerProvider),
        ),
        data: (CustomerListState value) => _CustomerListBody(state: value),
      ),
    );
  }

  Future<void> _showFilters(BuildContext context, WidgetRef ref) async {
    final CustomerFilter initial =
        ref.read(customerListControllerProvider).value?.query.filter ??
        const CustomerFilter();
    final CustomerFilter? selected = await showAppBottomSheet<CustomerFilter>(
      context: context,
      child: CustomerFilterSheet(initial: initial),
    );
    if (selected != null) {
      await ref
          .read(customerListControllerProvider.notifier)
          .applyFilter(selected);
    }
  }
}

class _CustomerListBody extends ConsumerWidget {
  const _CustomerListBody({required this.state});

  final CustomerListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.items.isEmpty) {
      return state.hasSearch || state.query.filter.isActive
          ? CustomerNoResults(
              onClear: () => ref
                  .read(customerListControllerProvider.notifier)
                  .clearSearch(),
            )
          : CustomerEmptyState(
              onAdd: () => context.push(AppRoutes.customerAdd),
            );
    }
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final formatter = ref.watch(currencyFormatterProvider);
    return RefreshIndicator(
      onRefresh: ref.read(customerListControllerProvider.notifier).refresh,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool grid =
              constraints.maxWidth >= AppConstants.expandedBreakpoint;
          final EdgeInsets padding = const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            96,
          );
          if (grid) {
            return GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: padding,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 520,
                mainAxisExtent: 142,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
              ),
              itemCount: state.items.length + (state.hasMore ? 1 : 0),
              itemBuilder: (BuildContext context, int index) =>
                  index == state.items.length
                  ? _LoadMore(loading: state.isLoadingMore)
                  : _card(context, state.items[index], formatter, locale),
            );
          }
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            itemCount: state.items.length + (state.hasMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) =>
                index == state.items.length
                ? _LoadMore(loading: state.isLoadingMore)
                : _card(context, state.items[index], formatter, locale),
          );
        },
      ),
    );
  }

  Widget _card(
    BuildContext context,
    Customer customer,
    AppCurrencyFormatter formatter,
    String locale,
  ) => CustomerCard(
    customer: customer,
    formattedOutstanding: formatter.format(
      customer.loan.outstandingAmountMinor / 100,
      locale: locale,
    ),
    onTap: () => context.push(AppRoutes.customerDetails(customer.id)),
  );
}

class _LoadMore extends ConsumerWidget {
  const _LoadMore({required this.loading});

  final bool loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: loading
          ? const CircularProgressIndicator()
          : TextButton(
              onPressed: ref
                  .read(customerListControllerProvider.notifier)
                  .loadMore,
              child: Text(AppLocalizations.of(context).loadMore),
            ),
    ),
  );
}
