import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/interceptors/retry_interceptor.dart';
import 'package:vasool_os/core/services/app_logger.dart';

// `ErrorInterceptorHandler.next`/`.resolve` complete an internal Future that
// nothing else listens to in these tests; left unhandled, Dart reports it as
// an uncaught async error and fails the test even though the interceptor
// behaved correctly. This subclass just exposes that future so tests can
// drain it.
final class _DrainableHandler extends ErrorInterceptorHandler {
  Future<void> drain() => future.then((_) {}, onError: (_) {});
}

final class _NoopLogger implements AppLogger {
  @override
  void debug(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) {}

  @override
  void info(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void warning(String message, [Map<String, Object?> context = const {}]) {}
}

void main() {
  group('RetryInterceptor', () {
    // A host-lookup failure never resolves any better a moment later, so
    // the interceptor should hand the error straight back — no delay, no
    // dio.fetch — instead of paying for 3 doomed retries. We can't easily
    // mock Dio's transport here, but the "no retry" path returns before any
    // Future.delayed, so it completes near-instantly; the "would retry"
    // path always waits at least `initialDelay` first. Elapsed time is a
    // reliable, mock-free signal for which branch ran.
    test('does not retry when the host cannot be resolved', () async {
      final interceptor = RetryInterceptor(
        dio: Dio(),
        logger: _NoopLogger(),
        initialDelay: const Duration(milliseconds: 200),
      );
      final DioException err = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
        error: const SocketException("Failed host lookup: 'api.invalid'"),
      );

      final handler = _DrainableHandler();
      final Future<void> drained = handler.drain();
      final Stopwatch stopwatch = Stopwatch()..start();
      await interceptor.onError(err, handler);
      stopwatch.stop();
      await drained;

      expect(stopwatch.elapsedMilliseconds, lessThan(100));
    });

    test('does not retry the iOS-style host-lookup message either', () async {
      final interceptor = RetryInterceptor(
        dio: Dio(),
        logger: _NoopLogger(),
        initialDelay: const Duration(milliseconds: 200),
      );
      final DioException err = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
        error: const SocketException(
          'Failed host lookup: nodename nor servname provided, or not known',
        ),
      );

      final handler = _DrainableHandler();
      final Future<void> drained = handler.drain();
      final Stopwatch stopwatch = Stopwatch()..start();
      await interceptor.onError(err, handler);
      stopwatch.stop();
      await drained;

      expect(stopwatch.elapsedMilliseconds, lessThan(100));
    });

    test('still retries other, potentially transient, connection errors', () async {
      final interceptor = RetryInterceptor(
        dio: Dio(),
        logger: _NoopLogger(),
        initialDelay: const Duration(milliseconds: 150),
      );
      final DioException err = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
        error: const SocketException('Connection refused'),
      );

      final handler = _DrainableHandler();
      final Future<void> drained = handler.drain();
      final Stopwatch stopwatch = Stopwatch()..start();
      await interceptor.onError(err, handler);
      stopwatch.stop();
      await drained;

      expect(stopwatch.elapsedMilliseconds, greaterThanOrEqualTo(150));
    });

    test('gives up once maxRetries is reached, regardless of error type', () async {
      final interceptor = RetryInterceptor(
        dio: Dio(),
        logger: _NoopLogger(),
        initialDelay: const Duration(milliseconds: 150),
      );
      final DioException err = DioException(
        requestOptions: RequestOptions(
          path: '/test',
          extra: <String, Object?>{'request_retry_count': 3},
        ),
        type: DioExceptionType.connectionError,
        error: const SocketException('Connection refused'),
      );

      final handler = _DrainableHandler();
      final Future<void> drained = handler.drain();
      final Stopwatch stopwatch = Stopwatch()..start();
      await interceptor.onError(err, handler);
      stopwatch.stop();
      await drained;

      expect(stopwatch.elapsedMilliseconds, lessThan(100));
    });
  });
}
