import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/constants/app_constants.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_user.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_action_controller.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_details_controller.dart';
import 'package:vasool_os/features/collection/presentation/widgets/collection_timeline.dart';
import 'package:vasool_os/features/collection/presentation/widgets/edit_collection_sheet.dart';
import 'package:vasool_os/features/collection/presentation/widgets/outstanding_amount_card.dart';
import 'package:vasool_os/features/collection/presentation/widgets/payment_dialog.dart';
import 'package:vasool_os/features/collection/presentation/widgets/payment_status_badge.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_details_controller.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CollectionDetailsPage extends ConsumerWidget {
  const CollectionDetailsPage({required this.collectionId, super.key});

  final String collectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final AsyncValue<Collection?> value = ref.watch(
      collectionDetailsProvider(collectionId),
    );
    return Scaffold(
      appBar: VasoolAppBar(title: strings.collectionDetails),
      body: value.when(
        loading: () => AppLoadingIndicator(label: strings.collectionDetails),
        error: (Object error, StackTrace stack) => AppErrorState(
          title: strings.unexpectedError,
          message: error.toString(),
          retryLabel: strings.retry,
          onRetry: () =>
              ref.invalidate(collectionDetailsProvider(collectionId)),
        ),
        data: (Collection? collection) => collection == null
            ? AppEmptyState(
                icon: Icons.receipt_long_outlined,
                title: strings.noCollectionsYet,
                message: strings.noCollectionsMessage,
              )
            : _CollectionDetails(collection: collection),
      ),
    );
  }
}

class _CollectionDetails extends ConsumerWidget {
  const _CollectionDetails({required this.collection});

  final Collection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final customer = ref.watch(customerDetailsProvider(collection.customerId));
    final formatter = ref.watch(currencyFormatterProvider);
    final dates = ref.watch(dateFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => formatter.format(minor / 100, locale: locale);

    final session = ref.watch(authenticationControllerProvider).value;
    final UserRole? role = session?.user.role;
    final String? currentUserId = session?.user.id;

    final bool canEditCollection =
        role == UserRole.superAdmin ||
        role == UserRole.partner ||
        role == UserRole.manager ||
        (role == UserRole.collector && collection.collectorId == currentUserId);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppConstants.expandedBreakpoint,
        ),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: <Widget>[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          customer.value?.fullName ?? strings.customers,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      PaymentStatusBadge(status: collection.status),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SelectableText(collection.collectionCode),
                  Text(
                    '${strings.startDate}: ${dates.date(collection.scheduledDate, locale)}',
                  ),
                  Text(
                    'Sync: ${collection.syncStatus.name}'
                    '${collection.lastSyncError == null ? '' : ' · ${collection.lastSyncError}'}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            OutstandingAmountCard(
              due: money(collection.dueAmountMinor),
              paid: money(collection.paidAmountMinor),
              remaining: money(collection.remainingAmountMinor),
            ),
            if (collection.notes.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              AppCard(child: Text(collection.notes)),
            ],
            const SizedBox(height: AppSpacing.md),
            CollectionTimeline(collection: collection),
            const SizedBox(height: AppSpacing.lg),
            if (collection.isActionable) ...<Widget>[
              AppPrimaryButton(
                label: strings.recordPayment,
                icon: Icons.payments_outlined,
                onPressed: () =>
                    context.push(AppRoutes.collectionPayment(collection.id)),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppSecondaryButton(
                label: strings.missedCollections,
                icon: Icons.event_busy_outlined,
                onPressed: () => _missed(context, ref),
              ),
            ],
            if (canEditCollection) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              AppSecondaryButton(
                label: 'Edit Collection',
                icon: Icons.edit_outlined,
                onPressed: () => _edit(context, ref),
              ),
            ],
            if (collection.status != PaymentStatus.cancelled &&
                collection.status != PaymentStatus.paid) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              TextButton.icon(
                onPressed: () => _cancel(context, ref),
                icon: const Icon(Icons.cancel_outlined),
                label: Text(strings.cancel),
              ),
            ],
            if (collection.syncStatus == CollectionSyncStatus.failed)
              AppSecondaryButton(
                label: strings.retry,
                icon: Icons.sync,
                onPressed: () => ref
                    .read(collectionActionControllerProvider.notifier)
                    .retry(collection.id),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final Collection? updated = await showEditCollectionSheet(
      context: context,
      collection: collection,
    );
    if (context.mounted && updated != null) {
      showAppSnackBar(context, message: 'Collection updated successfully.');
    }
  }

  Future<void> _missed(BuildContext context, WidgetRef ref) async {
    final strings = AppLocalizations.of(context);
    final String? notes = await showCollectionNoteDialog(
      context: context,
      title: strings.missedCollections,
      message: strings.outstanding,
      confirmLabel: strings.confirm,
    );
    if (notes == null) return;
    final Collection? result = await ref
        .read(collectionActionControllerProvider.notifier)
        .markMissed(collection.id, notes: notes);
    if (context.mounted) {
      showAppSnackBar(
        context,
        message: result == null
            ? strings.unexpectedError
            : strings.missedCollections,
        isError: result == null,
      );
    }
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final strings = AppLocalizations.of(context);
    final String? notes = await showCollectionNoteDialog(
      context: context,
      title: strings.cancel,
      message: strings.unexpectedError,
      confirmLabel: strings.confirm,
      destructive: true,
    );
    if (notes == null) return;
    final Collection? result = await ref
        .read(collectionActionControllerProvider.notifier)
        .cancel(collection.id, notes: notes, confirmed: true);
    if (context.mounted) {
      showAppSnackBar(
        context,
        message: result == null ? strings.unexpectedError : strings.cancel,
        isError: result == null,
      );
    }
  }
}
