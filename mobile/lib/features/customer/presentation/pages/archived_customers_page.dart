import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/core/utils/currency_formatter.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_card.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_states.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

final FutureProvider<List<Customer>> archivedCustomersProvider =
    FutureProvider.autoDispose<List<Customer>>(
      (Ref ref) => ref.watch(getArchivedCustomersProvider).call(),
    );

class ArchivedCustomersPage extends ConsumerWidget {
  const ArchivedCustomersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<Customer>> archived = ref.watch(
      archivedCustomersProvider,
    );
    return Scaffold(
      appBar: VasoolAppBar(title: l10n.archivedCustomers),
      body: archived.when(
        loading: () => const CustomerLoadingSkeleton(),
        error: (Object error, StackTrace stackTrace) => AppErrorState(
          title: l10n.unexpectedError,
          message: l10n.customersLoadError,
          retryLabel: l10n.retry,
          onRetry: () => ref.invalidate(archivedCustomersProvider),
        ),
        data: (List<Customer> items) => items.isEmpty
            ? AppEmptyState(
                icon: Icons.archive_outlined,
                title: l10n.noArchivedCustomers,
                message: l10n.noArchivedCustomersMessage,
              )
            : _ArchivedList(items: items),
      ),
    );
  }
}

class _ArchivedList extends ConsumerWidget {
  const _ArchivedList({required this.items});

  final List<Customer> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final AppCurrencyFormatter formatter = ref.watch(
      currencyFormatterProvider,
    );
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (BuildContext context, int index) {
        final Customer customer = items[index];
        return CustomerCard(
          customer: customer,
          formattedOutstanding: formatter.format(
            customer.loan.outstandingAmountMinor / 100,
            locale: locale,
          ),
          onTap: () =>
              context.push(AppRoutes.customerDetails(customer.id)),
        );
      },
    );
  }
}
