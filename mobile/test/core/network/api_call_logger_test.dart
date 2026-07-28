import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/api_call_logger.dart';
import 'package:vasool_os/core/services/app_logger.dart';

void main() {
  group('logApiCall', () {
    test('logs a debug entry on request and on success, returns the result', () async {
      final logger = _RecordingLogger();

      final int result = await logApiCall(
        logger,
        'GetCustomers',
        () async => 42,
        context: <String, Object?>{'page': 1},
      );

      expect(result, 42);
      expect(logger.debugMessages, <String>[
        'GetCustomers requested',
        'GetCustomers succeeded',
      ]);
      expect(logger.errorMessages, isEmpty);
    });

    test('logs an error entry and rethrows on failure', () async {
      final logger = _RecordingLogger();
      final Exception failure = Exception('boom');

      await expectLater(
        () => logApiCall(logger, 'CreateCustomer', () async => throw failure),
        throwsA(same(failure)),
      );

      expect(logger.debugMessages, <String>['CreateCustomer requested']);
      expect(logger.errorMessages, <String>['CreateCustomer failed']);
      expect(logger.lastError, same(failure));
    });
  });
}

final class _RecordingLogger implements AppLogger {
  final List<String> debugMessages = <String>[];
  final List<String> errorMessages = <String>[];
  Object? lastError;

  @override
  void debug(String message, [Map<String, Object?> context = const {}]) {
    debugMessages.add(message);
  }

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) {
    errorMessages.add(message);
    lastError = error;
  }

  @override
  void info(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void warning(String message, [Map<String, Object?> context = const {}]) {}
}
