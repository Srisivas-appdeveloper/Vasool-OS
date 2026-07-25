import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/sync/sync_providers.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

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
      return Chip(
        avatar: const Icon(Icons.wifi_off, size: 16, color: Colors.orange),
        label: Text(strings.offline, style: const TextStyle(fontSize: 12)),
        backgroundColor: Colors.orange.shade50,
        visualDensity: VisualDensity.compact,
      );
    }

    if (state.isSyncing) {
      return Chip(
        avatar: const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: Text(strings.syncing, style: const TextStyle(fontSize: 12)),
        backgroundColor: Colors.blue.shade50,
        visualDensity: VisualDensity.compact,
      );
    }

    if (failed > 0) {
      return InkWell(
        onTap: () => ref.read(syncEngineProvider).syncNow(),
        borderRadius: BorderRadius.circular(16),
        child: Chip(
          avatar: const Icon(Icons.sync_problem, size: 16, color: Colors.red),
          label: Text(strings.failedCount(failed), style: const TextStyle(fontSize: 12, color: Colors.red)),
          backgroundColor: Colors.red.shade50,
          visualDensity: VisualDensity.compact,
        ),
      );
    }

    if (pending > 0) {
      return InkWell(
        onTap: () => ref.read(syncEngineProvider).syncNow(),
        borderRadius: BorderRadius.circular(16),
        child: Chip(
          avatar: const Icon(Icons.sync, size: 16, color: Colors.blue),
          label: Text(strings.pendingCount(pending), style: const TextStyle(fontSize: 12, color: Colors.blue)),
          backgroundColor: Colors.blue.shade50,
          visualDensity: VisualDensity.compact,
        ),
      );
    }

    return Tooltip(
      message: strings.lastSynced,
      child: IconButton(
        icon: const Icon(Icons.cloud_done, color: Colors.green, size: 20),
        onPressed: () => ref.read(syncEngineProvider).syncNow(),
      ),
    );
  }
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

    final Color bgColor = state.isOffline ? Colors.amber.shade700 : Colors.red.shade700;
    final String message = state.isOffline
        ? strings.offlineBannerMessage
        : strings.failedCount(state.failedCount);

    return MaterialBanner(
      content: Text(message, style: const TextStyle(color: Colors.white, fontSize: 13)),
      leading: Icon(state.isOffline ? Icons.wifi_off : Icons.warning_amber, color: Colors.white),
      backgroundColor: bgColor,
      actions: <Widget>[
        TextButton(
          onPressed: () => ref.read(syncEngineProvider).syncNow(),
          child: Text(strings.syncNow, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
