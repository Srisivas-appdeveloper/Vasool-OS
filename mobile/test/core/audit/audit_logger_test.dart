import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/audit/audit_event.dart';

class InMemoryAuditLogger {
  final Map<String, AuditEvent> _storage = <String, AuditEvent>{};

  Future<void> logEvent(AuditEvent event) async {
    _storage[event.id] = event;
  }

  Future<List<AuditEvent>> getAuditLogs({AuditEventType? type, String? actorId}) async {
    return _storage.values
        .where((e) => type == null || e.eventType == type)
        .where((e) => actorId == null || e.actorId == actorId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> clearLogs() async {
    _storage.clear();
  }
}

void main() {
  group('AuditLogger Event Tracking & Filtering', () {
    late InMemoryAuditLogger logger;

    setUp(() {
      logger = InMemoryAuditLogger();
    });

    test('logs audit events and retrieves by eventType and actorId', () async {
      final loginEvent = AuditEvent(
        id: 'evt_1',
        eventType: AuditEventType.loginSuccess,
        actorId: 'usr_100',
        timestamp: DateTime.now().toUtc(),
        details: const <String, Object?>{'ip': '192.168.1.1'},
      );

      final collectionEvent = AuditEvent(
        id: 'evt_2',
        eventType: AuditEventType.collectionEntry,
        actorId: 'usr_100',
        timestamp: DateTime.now().toUtc(),
        details: const <String, Object?>{'collectionId': 'col_50'},
      );

      await logger.logEvent(loginEvent);
      await logger.logEvent(collectionEvent);

      final loginLogs = await logger.getAuditLogs(type: AuditEventType.loginSuccess);
      expect(loginLogs.length, equals(1));
      expect(loginLogs.first.id, equals('evt_1'));

      final userLogs = await logger.getAuditLogs(actorId: 'usr_100');
      expect(userLogs.length, equals(2));
    });
  });
}
