import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/constants/app_constants.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_action_controller.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_details_controller.dart';
import 'package:vasool_os/features/collection/presentation/widgets/collection_timeline.dart';
import 'package:vasool_os/features/collection/presentation/widgets/outstanding_amount_card.dart';
import 'package:vasool_os/features/collection/presentation/widgets/payment_dialog.dart';
import 'package:vasool_os/features/collection/presentation/widgets/payment_status_badge.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_details_controller.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CollectionDetailsPage extends ConsumerWidget {
  const CollectionDetailsPage({required this.collectionId, super.key});

  final String collectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Collection?> value = ref.watch(
      collectionDetailsProvider(collectionId),
    );
    return Scaffold(
      appBar: const VasoolAppBar(title: 'Collection details'),
      body: value.when(
        loading: () => const AppLoadingIndicator(label: 'Loading collection'),
        error: (Object error, StackTrace stack) => AppErrorState(
          title: 'Collection unavailable',
          message: error.toString(),
          retryLabel: 'Retry',
          onRetry: () =>
              ref.invalidate(collectionDetailsProvider(collectionId)),
        ),
        data: (Collection? collection) => collection == null
            ? const AppEmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'Collection not found',
                message: 'It may have been removed from this device.',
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
    final customer = ref.watch(customerDetailsProvider(collection.customerId));
    final formatter = ref.watch(currencyFormatterProvider);
    final dates = ref.watch(dateFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => formatter.format(minor / 100, locale: locale);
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
                          customer.value?.fullName ?? 'Customer',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      PaymentStatusBadge(status: collection.status),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SelectableText(collection.collectionCode),
                  Text(
                    'Scheduled ${dates.date(collection.scheduledDate, locale)}',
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
                label: 'Record payment',
                icon: Icons.payments_outlined,
                onPressed: () =>
                    context.push(AppRoutes.collectionPayment(collection.id)),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppSecondaryButton(
                label: 'Mark missed',
                icon: Icons.event_busy_outlined,
                onPressed: () => _missed(context, ref),
              ),
            ],
            if (collection.status != PaymentStatus.cancelled &&
                collection.status != PaymentStatus.paid) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              TextButton.icon(
                onPressed: () => _cancel(context, ref),
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Cancel collection'),
              ),
            ],
            if (collection.syncStatus == CollectionSyncStatus.failed)
              AppSecondaryButton(
                label: 'Retry failed sync',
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

  Future<void> _missed(BuildContext context, WidgetRef ref) async {
    final String? notes = await showCollectionNoteDialog(
      context: context,
      title: 'Mark collection missed?',
      message: 'The outstanding amount will remain unchanged.',
      confirmLabel: 'Mark missed',
    );
    if (notes == null) return;
    final Collection? result = await ref
        .read(collectionActionControllerProvider.notifier)
        .markMissed(collection.id, notes: notes);
    if (context.mounted) {
      showAppSnackBar(
        context,
        message: result == null
            ? 'Could not update collection'
            : 'Collection marked missed',
        isError: result == null,
      );
    }
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final String? notes = await showCollectionNoteDialog(
      context: context,
      title: 'Cancel collection?',
      message: 'Cancellation is recorded in the audit-ready history.',
      confirmLabel: 'Cancel collection',
      destructive: true,
    );
    if (notes == null) return;
    final Collection? result = await ref
        .read(collectionActionControllerProvider.notifier)
        .cancel(collection.id, notes: notes, confirmed: true);
    if (context.mounted) {
      showAppSnackBar(
        context,
        message: result == null
            ? 'Could not cancel collection'
            : 'Collection cancelled',
        isError: result == null,
      );
    }
  }
}
