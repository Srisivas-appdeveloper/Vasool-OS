import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/security/session_timeout_service.dart';

void main() {
  group('DefaultSessionTimeoutService Inactivity Detection', () {
    test('detects timeout after configured duration', () async {
      final service = DefaultSessionTimeoutService(
        timeoutDuration: const Duration(milliseconds: 50),
        checkInterval: const Duration(milliseconds: 10),
      );

      expect(service.isTimedOut(), isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(service.isTimedOut(), isTrue);

      service.recordUserActivity();
      expect(service.isTimedOut(), isFalse);
    });

    test('triggers onTimeout callback when timer fires', () async {
      final service = DefaultSessionTimeoutService(
        timeoutDuration: const Duration(milliseconds: 10),
        checkInterval: const Duration(milliseconds: 10),
      );

      bool timedOut = false;
      service.startMonitoring(onTimeout: () => timedOut = true);

      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(timedOut, isTrue);

      service.stopMonitoring();
    });
  });
}
