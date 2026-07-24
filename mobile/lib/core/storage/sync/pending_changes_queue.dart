import 'package:hive/hive.dart';
import 'package:vasool_os/core/storage/sync/sync_mutation.dart';

abstract interface class SyncQueue {
  Future<void> enqueue(SyncMutation mutation);

  Future<List<SyncMutation>> pending({int limit = 100});

  Future<void> remove(String mutationId);

  Future<void> replace(SyncMutation mutation);

  Stream<int> watchCount();
}

abstract interface class PendingChangesQueue implements SyncQueue {}

final class HivePendingChangesQueue implements PendingChangesQueue {
  HivePendingChangesQueue(this._box);

  final Box<Object?> _box;

  @override
  Future<void> enqueue(SyncMutation mutation) =>
      _box.put(mutation.id, mutation.toJson());

  @override
  Future<List<SyncMutation>> pending({int limit = 100}) async {
    final List<SyncMutation> mutations =
        _box.values
            .whereType<Map<Object?, Object?>>()
            .map(
              (Map<Object?, Object?> value) => SyncMutation.fromJson(
                value.map(
                  (Object? key, Object? item) => MapEntry(key.toString(), item),
                ),
              ),
            )
            .toList()
          ..sort(
            (SyncMutation left, SyncMutation right) =>
                left.occurredAt.compareTo(right.occurredAt),
          );
    return mutations.take(limit).toList(growable: false);
  }

  @override
  Future<void> remove(String mutationId) => _box.delete(mutationId);

  @override
  Future<void> replace(SyncMutation mutation) =>
      _box.put(mutation.id, mutation.toJson());

  @override
  Stream<int> watchCount() async* {
    yield _box.length;
    await for (final BoxEvent _ in _box.watch()) {
      yield _box.length;
    }
  }
}
