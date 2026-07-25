import 'package:hive/hive.dart';
import 'package:vasool_os/features/notifications/data/models/app_notification_model.dart';
import 'package:vasool_os/features/notifications/domain/entities/app_notification.dart';

abstract interface class NotificationRepository {
  Future<List<AppNotification>> getNotifications({
    NotificationCategory? category,
    String? search,
  });

  Future<int> getUnreadCount();

  Stream<int> watchUnreadCount();

  Future<void> saveNotification(AppNotification notification);

  Future<void> markAsRead(String notificationId);

  Future<void> markAllAsRead();

  Future<void> deleteNotification(String notificationId);

  Future<void> clearAll();
}

final class HiveNotificationRepository implements NotificationRepository {
  HiveNotificationRepository(this._box);

  final Box<Object?> _box;

  @override
  Future<List<AppNotification>> getNotifications({
    NotificationCategory? category,
    String? search,
  }) async {
    final String query = (search ?? '').trim().toLowerCase();
    final List<AppNotification> items = _box.values
        .whereType<Map<Object?, Object?>>()
        .map(
          (e) => AppNotificationModel.fromJson(
            e.map((k, v) => MapEntry(k.toString(), v)),
          ).toDomain(),
        )
        .where((n) => category == null || n.category == category)
        .where(
          (n) =>
              query.isEmpty ||
              n.title.toLowerCase().contains(query) ||
              n.body.toLowerCase().contains(query),
        )
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  @override
  Future<int> getUnreadCount() async => _box.values
      .whereType<Map<Object?, Object?>>()
      .map((e) => AppNotificationModel.fromJson(e.map((k, v) => MapEntry(k.toString(), v))).toDomain())
      .where((n) => !n.isRead)
      .length;

  @override
  Stream<int> watchUnreadCount() async* {
    yield await getUnreadCount();
    await for (final BoxEvent _ in _box.watch()) {
      yield await getUnreadCount();
    }
  }

  @override
  Future<void> saveNotification(AppNotification notification) async {
    final model = AppNotificationModel.fromDomain(notification);
    await _box.put(notification.id, model.toJson());
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final Map<Object?, Object?>? raw = _box.get(notificationId) as Map<Object?, Object?>?;
    if (raw == null) return;
    final AppNotification current = AppNotificationModel.fromJson(
      raw.map((k, v) => MapEntry(k.toString(), v)),
    ).toDomain();
    final updated = current.copyWith(isRead: true);
    await _box.put(notificationId, AppNotificationModel.fromDomain(updated).toJson());
  }

  @override
  Future<void> markAllAsRead() async {
    final List<AppNotification> all = await getNotifications();
    for (final AppNotification item in all) {
      if (!item.isRead) {
        await markAsRead(item.id);
      }
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) =>
      _box.delete(notificationId);

  @override
  Future<void> clearAll() => _box.clear();
}
