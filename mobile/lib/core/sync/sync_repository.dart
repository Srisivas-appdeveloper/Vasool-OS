import 'package:hive/hive.dart';
import 'package:vasool_os/core/sync/sync_status.dart';

abstract interface class SyncRepository {
  Future<DateTime?> getLastSyncTime();

  Future<void> saveLastSyncTime(DateTime time);

  Future<SyncState> getSyncState();

  Future<void> saveSyncState(SyncState state);

  Future<void> clear();
}

final class HiveSyncRepository implements SyncRepository {
  HiveSyncRepository(this._box);

  static const String _lastSyncTimeKey = 'sync_engine_last_sync_time';
  static const String _syncStateKey = 'sync_engine_state';

  final Box<Object?> _box;

  @override
  Future<DateTime?> getLastSyncTime() async {
    final String? iso = _box.get(_lastSyncTimeKey) as String?;
    return iso != null ? DateTime.parse(iso) : null;
  }

  @override
  Future<void> saveLastSyncTime(DateTime time) =>
      _box.put(_lastSyncTimeKey, time.toUtc().toIso8601String());

  @override
  Future<SyncState> getSyncState() async {
    final DateTime? lastTime = await getLastSyncTime();
    return SyncState(lastSyncTime: lastTime);
  }

  @override
  Future<void> saveSyncState(SyncState state) async {
    if (state.lastSyncTime != null) {
      await saveLastSyncTime(state.lastSyncTime!);
    }
  }

  @override
  Future<void> clear() async {
    await _box.delete(_lastSyncTimeKey);
    await _box.delete(_syncStateKey);
  }
}
