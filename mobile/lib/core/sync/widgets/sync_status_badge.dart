import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/sync/sync_providers.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class SyncStatusBadge extends ConsumerWidget {
  const SyncStatusBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final AsyncValue<SyncState> syncStateAsync = ref.watch(syncStatusProvider);
    final AsyncValue<int> pendingAsync = ref.watch(pendingSyncCountProvider);
    final AsyncValue<int> failedAsync = ref.watch(failedSyncCountProvider);

    final SyncState state = syncStateAsync.value ?? const SyncState();
    final int pending = pendingAsync.value ?? 0;
    final int failed = failedAsync.value ?? 0;

    if (state.isOffline) {
      return _StatusChip(
        icon: Icons.wifi_off,
        label: strings.offline,
        color: AppColors.pending,
      );
    }

    if (state.isSyncing) {
      return _StatusChip(
        avatar: const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: strings.syncing,
        color: AppColors.info,
      );
    }

    if (failed > 0) {
      return InkWell(
        onTap: () => ref.read(syncEngineProvider).syncNow(),
        borderRadius: BorderRadius.circular(16),
        child: _StatusChip(
          icon: Icons.sync_problem,
          label: strings.failedCount(failed),
          color: AppColors.overdue,
        ),
      );
    }

    if (pending > 0) {
      return InkWell(
        onTap: () => ref.read(syncEngineProvider).syncNow(),
        borderRadius: BorderRadius.circular(16),
        child: _StatusChip(
          icon: Icons.sync,
          label: strings.pendingCount(pending),
          color: AppColors.info,
        ),
      );
    }

    return Tooltip(
      message: strings.lastSynced,
      child: IconButton(
        icon: const Icon(Icons.cloud_done, color: AppColors.collected, size: 20),
        onPressed: () => ref.read(syncEngineProvider).syncNow(),
      ),
    );
  }
}

/// A pill-shaped status indicator tinted with a semantic [AppColors] status
/// color. Uses an alpha-blended tint of that color for the background
/// instead of a fixed Material shade (e.g. `Colors.orange.shade50`), which
/// only looks right against a light/white surface — the tint here reads
/// correctly against both light and dark card/scaffold backgrounds.
class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.color,
    this.icon,
    this.avatar,
  }) : assert(icon != null || avatar != null, 'Provide an icon or an avatar.');

  final Widget? avatar;
  final Color color;
  final IconData? icon;
  final String label;

  @override
  Widget build(BuildContext context) => Chip(
    avatar: avatar ?? Icon(icon, size: 16, color: color),
    label: Text(label, style: TextStyle(fontSize: 12, color: color)),
    backgroundColor: color.withValues(alpha: 0.15),
    side: BorderSide.none,
    visualDensity: VisualDensity.compact,
  );
}

class SyncStateBanner extends ConsumerWidget {
  const SyncStateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final AsyncValue<SyncState> syncStateAsync = ref.watch(syncStatusProvider);
    final SyncState state = syncStateAsync.value ?? const SyncState();

    if (!state.isOffline && state.failedCount == 0) {
      return const SizedBox.shrink();
    }

    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    // Both banner backgrounds are fixed, fully-saturated brand colors
    // (not theme surfaces), so a white foreground keeps enough contrast in
    // either app theme — the same convention Material's own SnackBar/
    // MaterialBanner defaults use for colored variants.
    final Color bgColor = state.isOffline ? AppColors.pending : colorScheme.error;
    final String message = state.isOffline
        ? strings.offlineBannerMessage
        : strings.failedCount(state.failedCount);

    return MaterialBanner(
      content: Text(message, style: const TextStyle(color: Colors.white, fontSize: 13)),
      leading: Icon(
        state.isOffline ? Icons.wifi_off : Icons.warning_amber,
        color: Colors.white,
      ),
      backgroundColor: bgColor,
      actions: <Widget>[
        TextButton(
          onPressed: () => ref.read(syncEngineProvider).syncNow(),
          child: Text(
            strings.syncNow,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
