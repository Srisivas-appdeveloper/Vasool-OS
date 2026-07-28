import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vasool_os/core/providers/app_invalidator.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/core/sync/sync_providers.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class SyncStatusBanner extends ConsumerWidget {
  const SyncStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final syncAsync = ref.watch(syncStatusProvider);
    final pendingAsync = ref.watch(pendingSyncCountProvider);
    final failedAsync = ref.watch(failedSyncCountProvider);
    final lastSyncAsync = ref.watch(lastSyncTimeProvider);

    final pendingCount = pendingAsync.when(
      data: (v) => v,
      loading: () => 0,
      error: (_, __) => 0,
    );
    final failedCount = failedAsync.when(
      data: (v) => v,
      loading: () => 0,
      error: (_, __) => 0,
    );
    final lastSync = lastSyncAsync.when(
      data: (v) => v,
      loading: () => null,
      error: (_, __) => null,
    );

    final (label, color, icon) = syncAsync.when(
      data: (state) => switch (state.status) {
        SyncEngineStatus.syncing => (l10n.syncing, AppColors.info, Icons.sync),
        SyncEngineStatus.offline =>
          (l10n.offline, AppColors.pending, Icons.wifi_off),
        SyncEngineStatus.error => (
            state.lastErrorMessage != null
                ? 'Sync Error: ${state.lastErrorMessage}'
                : 'Sync Error',
            AppColors.overdue,
            Icons.sync_problem,
          ),
        _ => (l10n.online, AppColors.collected, Icons.sync_outlined),
      },
      loading: () => (l10n.syncing, AppColors.info, Icons.sync),
      error: (Object err, _) => ('Sync Error: $err', AppColors.overdue, Icons.sync_problem),
    );

    final isSyncing = syncAsync.when(
      data: (s) => s.isSyncing,
      loading: () => true,
      error: (_, __) => false,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          isSyncing
              ? SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: color,
                  ),
                )
              : Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Retry Sync Button
          Tooltip(
            message: 'Retry Sync',
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final engine = ref.read(syncEngineProvider);
                await engine.syncManager.retryFailedJobs();
                await engine.syncNow();
                ref.read(appInvalidatorProvider).invalidateAll();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh_rounded, size: 14, color: color),
                    const SizedBox(width: 2),
                    Text(
                      'Retry',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (pendingCount > 0) ...[
            const SizedBox(width: 4),
            _Badge(
              label: '${l10n.pendingQueue}: $pendingCount',
              color: AppColors.pending,
            ),
          ],
          if (failedCount > 0) ...[
            const SizedBox(width: 4),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => context.push(AppRoutes.failedSync),
              child: _Badge(
                label: '${l10n.failedQueue}: $failedCount',
                color: AppColors.overdue,
              ),
            ),
          ],
          if (lastSync != null) ...[
            const SizedBox(width: 8),
            Text(
              '${l10n.lastSynced}: ${DateFormat('hh:mm a').format(lastSync)}',
              style: TextStyle(fontSize: 10, color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      );
}
