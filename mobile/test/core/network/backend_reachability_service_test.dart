import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/config/app_config.dart';
import 'package:vasool_os/core/network/backend_reachability_service.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/services/app_logger.dart';

AppConfig _config() => AppConfig(
  environment: AppEnvironment.development,
  apiBaseUrl: Uri.parse('https://backend.example.test'),
  enableCertificatePinning: false,
);

void main() {
  group('DioBackendReachabilityService', () {
    test('probes the unversioned /health/live endpoint and returns null when reachable', () async {
      final probe = Dio();
      String? requestedUrl;
      probe.httpClientAdapter = _RecordingAdapter((RequestOptions options) {
        requestedUrl = options.uri.toString();
        return ResponseBody.fromString('{"status":"ok"}', 200);
      });

      final service = DioBackendReachabilityService(
        config: _config(),
        logger: const _SilentLogger(),
        probeClient: probe,
      );

      final NetworkException? result = await service.check();

      expect(result, isNull);
      expect(requestedUrl, 'https://backend.example.test/health/live');
    });

    test('maps a connection failure to the specific NetworkException', () async {
      final probe = Dio();
      probe.httpClientAdapter = _ThrowingAdapter(
        DioException(
          requestOptions: RequestOptions(path: '/health/live'),
          type: DioExceptionType.connectionError,
        ),
      );

      final service = DioBackendReachabilityService(
        config: _config(),
        logger: const _SilentLogger(),
        probeClient: probe,
      );

      final NetworkException? result = await service.check();

      expect(result, isA<NoInternetException>());
    });
  });
}

final class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this._respond);

  final ResponseBody Function(RequestOptions options) _respond;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _respond(options);
}

final class _ThrowingAdapter implements HttpClientAdapter {
  _ThrowingAdapter(this._error);

  final DioException _error;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => Future<ResponseBody>.error(_error);
}

final class _SilentLogger implements AppLogger {
  const _SilentLogger();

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
