import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/constants/app_constants.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_user.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/collection/presentation/providers/collection_providers.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_failure.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_details_controller.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_list_controller.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_avatar.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_badge.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_delete_options_dialog.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_photo_viewer_dialog.dart';
import 'package:vasool_os/features/customer/presentation/widgets/loan_summary_card.dart';
import 'package:vasool_os/features/customer/presentation/widgets/outstanding_card.dart';
import 'package:vasool_os/features/customer/presentation/widgets/photo_picker_bottom_sheet.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CustomerDetailsPage extends ConsumerWidget {
  const CustomerDetailsPage({required this.customerId, super.key});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<Customer?> customer = ref.watch(
      customerDetailsProvider(customerId),
    );
    final bool isArchived = customer.value?.isArchived ?? false;
    return Scaffold(
      appBar: VasoolAppBar(
        title: l10n.customerDetails,
        actions: <Widget>[
          IconButton(
            tooltip: l10n.editCustomer,
            onPressed: customer.value == null
                ? null
                : () => context.push(AppRoutes.customerEdit(customerId)),
            icon: const Icon(Icons.edit_outlined),
          ),
          if (isArchived)
            IconButton(
              tooltip: l10n.restoreCustomer,
              onPressed: () => _restore(context, ref, customer.value!),
              icon: const Icon(Icons.unarchive_outlined),
            )
          else
            IconButton(
              tooltip: l10n.deleteCustomer,
              onPressed: customer.value == null
                  ? null
                  : () => _delete(context, ref, customer.value!),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: customer.when(
        loading: () => AppLoadingIndicator(label: l10n.customerDetails),
        error: (Object error, StackTrace stackTrace) => AppErrorState(
          title: l10n.customerUnavailable,
          message: l10n.customerLoadError,
          retryLabel: l10n.retry,
          onRetry: () => ref.invalidate(customerDetailsProvider(customerId)),
        ),
        data: (Customer? value) => value == null
            ? AppEmptyState(
                icon: Icons.person_off_outlined,
                title: l10n.customerNotFound,
                message: l10n.customerRemovedMessage,
              )
            : _Details(customer: value),
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Customer customer,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool hasOutstandingLoan =
        customer.loan.outstandingAmountMinor > 0 ||
        customer.loan.balanceMinor > 0;
    final bool hasCollections = await ref
        .read(collectionRepositoryProvider)
        .hasCollectionsForCustomer(customer.id);
    if (!context.mounted) {
      return;
    }

    if (!hasOutstandingLoan && !hasCollections) {
      final bool confirmed = await showConfirmationDialog(
        context: context,
        title: l10n.deleteCustomerQuestion,
        message: l10n.confirmDeleteCustomer,
        confirmLabel: l10n.delete,
        cancelLabel: l10n.cancel,
        destructive: true,
      );
      if (!confirmed || !context.mounted) {
        return;
      }
      await _run(
        context,
        ref,
        action: () => ref
            .read(customerListControllerProvider.notifier)
            .delete(customer.id),
        successMessage: l10n.customerDeleted,
      );
      return;
    }

    final UserRole? role = ref
        .read(authenticationControllerProvider)
        .value
        ?.user
        .role;
    final bool canCascadeDelete = role == UserRole.superAdmin;
    if (!context.mounted) {
      return;
    }
    final CustomerDeleteChoice? choice = await showCustomerDeleteOptionsDialog(
      context,
      canCascadeDelete: canCascadeDelete,
    );
    if (!context.mounted) {
      return;
    }

    if (choice == CustomerDeleteChoice.archive) {
      await _run(
        context,
        ref,
        action: () => ref
            .read(customerListControllerProvider.notifier)
            .archive(customer.id),
        successMessage: l10n.customerArchived,
      );
    } else if (choice == CustomerDeleteChoice.cascadeDelete) {
      final bool confirmed = await showCascadeDeleteConfirmationDialog(context);
      if (!confirmed || !context.mounted) {
        return;
      }
      await _run(
        context,
        ref,
        action: () => ref
            .read(customerListControllerProvider.notifier)
            .cascadeDelete(customer.id),
        successMessage: l10n.customerDeleted,
      );
    }
  }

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
      ref.invalidate(customerDetailsProvider(customer.id));
      if (context.mounted) {
        showAppSnackBar(context, message: l10n.customerRestored);
      }
    } on Object catch (error) {
      if (context.mounted) {
        showAppSnackBar(context, message: error.toString(), isError: true);
      }
    }
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref, {
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    try {
      await action();
      if (context.mounted) {
        context.go(AppRoutes.customers);
        showAppSnackBar(context, message: successMessage);
      }
    } on CustomerFailure catch (error) {
      if (context.mounted) {
        showAppSnackBar(context, message: error.userMessage, isError: true);
      }
    } on Object catch (error) {
      if (context.mounted) {
        showAppSnackBar(context, message: error.toString(), isError: true);
      }
    }
  }
}

class _Details extends ConsumerWidget {
  const _Details({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final currency = ref.watch(currencyFormatterProvider);
    final dates = ref.watch(dateFormatterProvider);
    String money(int minor) => currency.format(minor / 100, locale: locale);
    final List<Widget> sections = <Widget>[
      AppCard(
        child: Row(
          children: <Widget>[
            CustomerAvatar(
              name: customer.fullName,
              photoPath: customer.photoPath,
              radius: 32,
              showEditBadge: true,
              onTap: () {
                final String? currentPhoto = customer.photoPath;
                if (currentPhoto != null && currentPhoto.isNotEmpty) {
                  CustomerPhotoViewerDialog.show(
                    context,
                    customerName: customer.fullName,
                    photoPath: currentPhoto,
                    onPhotoUpdated: (String? newPhotoPath) async {
                      final updated = customer.copyWith(
                        photoPath: newPhotoPath,
                        updatedAt: DateTime.now(),
                      );
                      await ref.read(customerRepositoryProvider).saveCustomer(updated);
                      ref.invalidate(customerDetailsProvider(customer.id));
                      ref.read(customerListControllerProvider.notifier).refresh();
                    },
                  );
                } else {
                  // Show picker directly
                  _showPhotoPicker(context, ref, customer);
                }
              },
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    customer.fullName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(AppLocalizations.of(context).codeAndPhone(customer.customerCode, customer.mobileNumber)),
                  const SizedBox(height: AppSpacing.xs),
                  CustomerBadge(status: customer.status),
                ],
              ),
            ),
          ],
        ),
      ),
      AppSectionHeader(title: l10n.accountSummary),
      OutstandingCard(
        outstanding: money(customer.loan.outstandingAmountMinor),
        paid: money(customer.loan.totalPaidMinor),
        balance: money(customer.loan.balanceMinor),
      ),
      AppSectionHeader(title: l10n.loanInformation),
      LoanSummaryCard(
        loan: customer.loan,
        loanAmount: money(customer.loan.loanAmountMinor),
        collectionAmount: money(customer.loan.collectionAmountMinor),
        startDate: dates.date(customer.loan.startDate, locale),
        endDate: dates.date(customer.loan.endDate, locale),
        nextCollectionDate: customer.loan.nextCollectionDate != null
            ? dates.date(customer.loan.nextCollectionDate!, locale)
            : null,
      ),
      AppSectionHeader(title: l10n.contactAndAddress),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _line(Icons.phone_outlined, customer.mobileNumber),
            if (customer.alternateNumber != null)
              _line(Icons.phone_android, customer.alternateNumber!),
            if (customer.email != null)
              _line(Icons.email_outlined, customer.email!),
            _line(
              Icons.location_on_outlined,
              '${customer.address}, ${customer.city}, '
              '${customer.state} ${customer.pinCode}',
            ),
          ],
        ),
      ),
      AppSectionHeader(title: l10n.notes),
      AppCard(
        child: Text(customer.notes.isEmpty ? l10n.noNotes : customer.notes),
      ),
      AppSectionHeader(title: l10n.paymentHistory),
      AppEmptyState(
        icon: Icons.receipt_long_outlined,
        title: l10n.noPaymentHistory,
        message: l10n.paymentHistoryPlaceholder,
      ),
    ];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppConstants.expandedBreakpoint,
        ),
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: sections.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (_, int index) => sections[index],
        ),
      ),
    );
  }

  Widget _line(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 20),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: SelectableText(text)),
      ],
    ),
  );

  Future<void> _showPhotoPicker(
    BuildContext context,
    WidgetRef ref,
    Customer customer,
  ) async {
    final String? newPath = await PhotoPickerBottomSheet.show(
      context,
      currentPhotoPath: customer.photoPath,
    );

    if (newPath == null) return;

    final String? photoPathToSave = newPath.isEmpty ? null : newPath;
    final Customer updated = customer.copyWith(
      photoPath: photoPathToSave,
      updatedAt: DateTime.now(),
    );

    await ref.read(customerRepositoryProvider).saveCustomer(updated);
    ref.invalidate(customerDetailsProvider(customer.id));
    ref.read(customerListControllerProvider.notifier).refresh();
  }
}
