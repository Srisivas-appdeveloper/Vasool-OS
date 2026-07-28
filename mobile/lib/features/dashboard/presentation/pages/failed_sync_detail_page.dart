import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:vasool_os/core/providers/app_invalidator.dart';
import 'package:vasool_os/core/sync/sync_providers.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/features/customer/data/repositories/customer_repository_impl.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';
import 'package:vasool_os/features/dashboard/presentation/pages/failed_sync_items_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

final failedJobDetailProvider =
    FutureProvider.family.autoDispose<SyncJob?, String>((ref, jobId) async {
  final engine = ref.watch(syncEngineProvider);
  final failedJobs = await engine.syncQueue.failed();
  for (final job in failedJobs) {
    if (job.jobId == jobId) {
      return job;
    }
  }
  return null;
});

class FailedSyncDetailPage extends ConsumerWidget {
  const FailedSyncDetailPage({required this.jobId, super.key});

  final String jobId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final jobAsync = ref.watch(failedJobDetailProvider(jobId));

    return Scaffold(
      appBar: VasoolAppBar(
        title: 'Failed Sync Details',
      ),
      body: SafeArea(
        child: jobAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Text(
              'Error loading sync job details: $err',
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
          data: (job) {
            if (job == null) {
              return const Center(child: Text('Sync job not found or already processed.'));
            }

            final DateFormat dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');
            final String requestPayloadJson =
                const JsonEncoder.withIndent('  ').convert(job.payload);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Overview Header Card
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadii.medium,
                      side: BorderSide(
                        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.overdue.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  job.entityType.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.overdue,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  job.operation.name.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.errorContainer,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'FAILED (${job.retryCount} Retries)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _DetailRow(label: 'Entity ID', value: job.entityId),
                          _DetailRow(label: 'Job ID', value: job.jobId),
                          _DetailRow(
                            label: 'Created Time',
                            value: dateFormat.format(job.createdAt),
                          ),
                          if (job.lastAttempt != null)
                            _DetailRow(
                              label: 'Last Retry Time',
                              value: dateFormat.format(job.lastAttempt!),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Diagnostics Card
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadii.medium,
                      side: BorderSide(
                        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Diagnostic Failure Reason',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.errorContainer.withValues(alpha: 0.3),
                              borderRadius: AppRadii.small,
                              border: Border.all(
                                color: theme.colorScheme.error.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              job.errorMessage ?? 'Unknown failure reason.',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                          if (job.requestUrl != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _DetailRow(label: 'Request URL', value: job.requestUrl!),
                          ],
                          if (job.responseCode != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            _DetailRow(
                              label: 'Response Code',
                              value: '${job.responseCode}',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Payload Card
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadii.medium,
                      side: BorderSide(
                        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Request Body (Payload)',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: AppRadii.small,
                            ),
                            child: SelectableText(
                              requestPayloadJson,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                              ),
                            ),
                          ),
                          if (job.responseBody != null && job.responseBody!.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Response Body',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest,
                                borderRadius: AppRadii.small,
                              ),
                              child: SelectableText(
                                job.responseBody!,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                            side: BorderSide(color: theme.colorScheme.error),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () => _confirmDeleteQueueItem(context, ref, job),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Delete Queue Item'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () async {
                            final engine = ref.read(syncEngineProvider);
                            await engine.syncManager.retryJob(job.jobId);
                            await engine.syncNow();
                            ref.read(appInvalidatorProvider).invalidateAll();
                            ref.invalidate(failedSyncJobsProvider);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Sync retry initiated')),
                              );
                              Navigator.of(context).pop();
                            }
                          },
                          icon: const Icon(Icons.sync_rounded),
                          label: Text(l10n.retry),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmDeleteQueueItem(
    BuildContext context,
    WidgetRef ref,
    SyncJob job,
  ) async {
    final bool isCustomerDelete =
        job.entityType == 'customer' && job.operation == SyncOperation.delete;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Queue Item'),
        content: Text(
          isCustomerDelete
              ? 'Are you sure you want to remove this delete job from the sync queue?\n\nThe customer will be restored to the active list.'
              : 'Are you sure you want to remove this failed item from the sync queue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete Item'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final engine = ref.read(syncEngineProvider);
      await engine.syncQueue.removeJob(job.jobId);

      if (isCustomerDelete) {
        final repo = ref.read(customerRepositoryProvider);
        if (repo is CustomerRepositoryImpl) {
          await repo.restoreCustomer(job.entityId);
        }
      }

      ref.read(appInvalidatorProvider).invalidateAll();
      ref.invalidate(failedSyncJobsProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Item removed from sync queue')),
        );
        Navigator.of(context).pop();
      }
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
