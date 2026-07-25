import 'package:hive/hive.dart';
import 'package:vasool_os/core/audit/audit_event.dart';

abstract interface class AuditLogger {
  Future<void> logEvent(AuditEvent event);

  Future<List<AuditEvent>> getAuditLogs({
    AuditEventType? type,
    String? actorId,
  });

  Future<void> clearLogs();
}

final class HiveAuditLogger implements AuditLogger {
  HiveAuditLogger(this._box);

  final Box<Object?> _box;

  @override
  Future<void> logEvent(AuditEvent event) async {
    await _box.put(event.id, event.toJson());
  }

  @override
  Future<List<AuditEvent>> getAuditLogs({
    AuditEventType? type,
    String? actorId,
  }) async {
    final List<AuditEvent> logs = _box.values
        .whereType<Map<Object?, Object?>>()
        .map((e) => AuditEvent.fromJson(e.map((k, v) => MapEntry(k.toString(), v))))
        .where((e) => type == null || e.eventType == type)
        .where((e) => actorId == null || e.actorId == actorId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return logs;
  }

  @override
  Future<void> clearLogs() => _box.clear();
}
