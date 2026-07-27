import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';

void main() {
  group('HiveAuditLogger', () {
    late Directory directory;
    late Box<Object?> box;
    late HiveAuditLogger logger;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('vasool_audit_test');
      Hive.init(directory.path);
      box = await Hive.openBox<Object?>('audit_logs');
      logger = HiveAuditLogger(box);
    });

    tearDown(() async {
      await box.close();
      await Hive.deleteBoxFromDisk('audit_logs');
      await directory.delete(recursive: true);
    });

    test('logEvent and getAuditLogs round-trip through the box', () async {
      final AuditEvent event = AuditEvent(
        id: 'event-1',
        eventType: AuditEventType.loginSuccess,
        actorId: 'user-1',
        timestamp: DateTime.utc(2026, 7, 24, 9),
        businessId: 'business-1',
        deviceId: 'device-1',
      );

      await logger.logEvent(event);
      final List<AuditEvent> logs = await logger.getAuditLogs();

      expect(logs, hasLength(1));
      expect(logs.single.id, 'event-1');
      expect(logs.single.eventType, AuditEventType.loginSuccess);
      expect(logs.single.businessId, 'business-1');
      expect(logs.single.deviceId, 'device-1');
    });

    test('filters by event type and actor id', () async {
      await logger.logEvent(
        AuditEvent(
          id: 'event-1',
          eventType: AuditEventType.loginSuccess,
          actorId: 'user-1',
          timestamp: DateTime.utc(2026, 7, 24, 9),
        ),
      );
      await logger.logEvent(
        AuditEvent(
          id: 'event-2',
          eventType: AuditEventType.adminAction,
          actorId: 'user-2',
          timestamp: DateTime.utc(2026, 7, 24, 10),
        ),
      );

      final List<AuditEvent> byType = await logger.getAuditLogs(
        type: AuditEventType.adminAction,
      );
      expect(byType, hasLength(1));
      expect(byType.single.id, 'event-2');

      final List<AuditEvent> byActor = await logger.getAuditLogs(
        actorId: 'user-1',
      );
      expect(byActor, hasLength(1));
      expect(byActor.single.id, 'event-1');
    });

    test('returns logs newest first', () async {
      await logger.logEvent(
        AuditEvent(
          id: 'event-older',
          eventType: AuditEventType.loginSuccess,
          actorId: 'user-1',
          timestamp: DateTime.utc(2026, 7, 24, 8),
        ),
      );
      await logger.logEvent(
        AuditEvent(
          id: 'event-newer',
          eventType: AuditEventType.loginSuccess,
          actorId: 'user-1',
          timestamp: DateTime.utc(2026, 7, 24, 9),
        ),
      );

      final List<AuditEvent> logs = await logger.getAuditLogs();
      expect(logs.map((AuditEvent e) => e.id).toList(), <String>[
        'event-newer',
        'event-older',
      ]);
    });

    test('clearLogs empties the box', () async {
      await logger.logEvent(
        AuditEvent(
          id: 'event-1',
          eventType: AuditEventType.loginSuccess,
          actorId: 'user-1',
          timestamp: DateTime.utc(2026, 7, 24, 9),
        ),
      );

      await logger.clearLogs();

      expect(await logger.getAuditLogs(), isEmpty);
    });
  });
}
