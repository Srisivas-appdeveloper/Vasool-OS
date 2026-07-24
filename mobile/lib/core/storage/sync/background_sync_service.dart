import 'package:vasool_os/core/storage/sync/sync_mutation.dart';

enum SyncTrigger { connectivityRestored, appResumed, manual, scheduled }

final class SyncReceipt {
  const SyncReceipt({
    required this.mutationId,
    required this.serverVersion,
    required this.synchronizedAt,
  });

  final String mutationId;
  final int serverVersion;
  final DateTime synchronizedAt;
}

abstract interface class SyncTransport {
  Future<SyncReceipt> push(SyncMutation mutation);
}

abstract interface class BackgroundSyncService {
  Future<void> synchronize({required SyncTrigger trigger});

  Future<void> cancel();
}
