import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_list_controller.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_card.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_search_bar.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_states.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CustomerSearchPage extends ConsumerStatefulWidget {
  const CustomerSearchPage({super.key});

  @override
  ConsumerState<CustomerSearchPage> createState() => _CustomerSearchPageState();
}

class _CustomerSearchPageState extends ConsumerState<CustomerSearchPage> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(customerListControllerProvider).value?.query.searchTerm,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<CustomerListState> result = ref.watch(
      customerListControllerProvider,
    );
    return Scaffold(
      appBar: VasoolAppBar(title: l10n.searchCustomers),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: CustomerSearchBar(
                controller: _search,
                onChanged: (String value) async => ref
                    .read(customerListControllerProvider.notifier)
                    .search(value),
                onClear: () {
                  _search.clear();
                  unawaited(
                    ref
                        .read(customerListControllerProvider.notifier)
                        .clearSearch(),
                  );
                },
              ),
            ),
            Expanded(
              child: result.when(
                loading: () => const CustomerLoadingSkeleton(),
                error: (Object error, StackTrace stackTrace) => AppErrorState(
                  title: l10n.searchUnavailable,
                  message: l10n.localSearchError,
                  retryLabel: l10n.retry,
                  onRetry: () => ref
                      .read(customerListControllerProvider.notifier)
                      .search(_search.text, immediate: true),
                ),
                data: (CustomerListState state) => _SearchResults(state: state),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.state});

  final CustomerListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.query.searchTerm.trim().isEmpty) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      return AppEmptyState(
        icon: Icons.manage_search,
        title: l10n.findCustomer,
        message: l10n.findCustomerMessage,
      );
    }
    if (state.items.isEmpty) {
      return CustomerNoResults(
        onClear: ref.read(customerListControllerProvider.notifier).clearSearch,
      );
    }
    final formatter = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: state.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (BuildContext context, int index) {
        final Customer customer = state.items[index];
        return CustomerCard(
          customer: customer,
          formattedOutstanding: formatter.format(
            customer.loan.outstandingAmountMinor / 100,
            locale: locale,
          ),
          onTap: () => context.push(AppRoutes.customerDetails(customer.id)),
        );
      },
    );
  }
}
