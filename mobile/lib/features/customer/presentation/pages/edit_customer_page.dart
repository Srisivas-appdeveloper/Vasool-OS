import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_details_controller.dart';
import 'package:vasool_os/features/customer/presentation/pages/customer_form_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class EditCustomerPage extends ConsumerWidget {
  const EditCustomerPage({required this.customerId, super.key});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<Customer?> customer = ref.watch(
      customerDetailsProvider(customerId),
    );
    return customer.when(
      loading: () =>
          Scaffold(body: AppLoadingIndicator(label: l10n.customerDetails)),
      error: (Object error, StackTrace stackTrace) => Scaffold(
        appBar: VasoolAppBar(title: l10n.editCustomer),
        body: AppErrorState(
          title: l10n.customerUnavailable,
          message: l10n.customerLoadError,
          retryLabel: l10n.retry,
          onRetry: () => ref.invalidate(customerDetailsProvider(customerId)),
        ),
      ),
      data: (Customer? value) => value == null
          ? Scaffold(
              appBar: VasoolAppBar(title: l10n.editCustomer),
              body: AppEmptyState(
                title: l10n.customerNotFound,
                message: l10n.customerRemovedMessage,
              ),
            )
          : CustomerFormPage(customer: value),
    );
  }
}
