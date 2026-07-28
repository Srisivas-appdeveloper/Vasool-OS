import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/core/utils/currency_formatter.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_user.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_list_controller.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_card.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_delete_options_dialog.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_states.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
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

  Future<void> _restore(
    BuildContext context,
    WidgetRef ref,
    Customer customer,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showConfirmationDialog(
      context: context,
      title: l10n.restoreCustomerQuestion,
      message: l10n.confirmRestoreCustomer,
      confirmLabel: l10n.restoreCustomer,
      cancelLabel: l10n.cancel,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    try {
      await ref
          .read(customerListControllerProvider.notifier)
          .restore(customer.id);
      if (context.mounted) {
        showAppSnackBar(context, message: l10n.customerRestored);
      }
    } on Object catch (error) {
      if (context.mounted) {
        showAppSnackBar(context, message: error.toString(), isError: true);
      }
    }
  }

  Future<void> _deletePermanently(
    BuildContext context,
    WidgetRef ref,
    Customer customer,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showCascadeDeleteConfirmationDialog(context);
    if (!confirmed || !context.mounted) {
      return;
    }
    try {
      await ref
          .read(customerListControllerProvider.notifier)
          .cascadeDelete(customer.id);
      if (context.mounted) {
        showAppSnackBar(context, message: l10n.customerDeleted);
      }
    } on Object catch (error) {
      if (context.mounted) {
        showAppSnackBar(context, message: error.toString(), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final AppCurrencyFormatter formatter = ref.watch(
      currencyFormatterProvider,
    );
    final bool canDeletePermanently =
        ref.watch(authenticationControllerProvider).value?.user.role ==
        UserRole.superAdmin;
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (BuildContext context, int index) {
        final Customer customer = items[index];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: CustomerCard(
                customer: customer,
                formattedOutstanding: formatter.format(
                  customer.loan.outstandingAmountMinor / 100,
                  locale: locale,
                ),
                onTap: () =>
                    context.push(AppRoutes.customerDetails(customer.id)),
              ),
            ),
            Column(
              children: <Widget>[
                IconButton(
                  tooltip: l10n.restoreCustomer,
                  icon: const Icon(Icons.unarchive_outlined),
                  onPressed: () => _restore(context, ref, customer),
                ),
                if (canDeletePermanently)
                  IconButton(
                    tooltip: l10n.deleteCustomer,
                    icon: Icon(
                      Icons.delete_forever_outlined,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    onPressed: () =>
                        _deletePermanently(context, ref, customer),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
