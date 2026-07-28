// ignore_for_file: prefer_initializing_formals
import 'package:dio/dio.dart';
import 'package:vasool_os/core/config/app_config.dart';
import 'package:vasool_os/core/network/interceptors/error_interceptor.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/services/app_logger.dart';

/// A fast, unauthenticated pre-flight probe against the backend's liveness
/// endpoint (`GET /health/live`, mounted at the API root — unversioned,
/// unlike every other endpoint under `/api/v1`). Used to fail fast with a
/// specific diagnosis (no internet vs. connection refused vs. timeout vs.
/// server error) *before* attempting login/registration, rather than
/// letting the first real request's failure double as the diagnosis.
abstract interface class BackendReachabilityService {
  Future<NetworkException?> check();
}

final class DioBackendReachabilityService implements BackendReachabilityService {
  DioBackendReachabilityService({
    required AppConfig config,
    required AppLogger logger,
    Dio? probeClient,
  }) : _config = config,
       _logger = logger,
       _probeClient =
           probeClient ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 5),
               receiveTimeout: const Duration(seconds: 5),
             ),
           );

  final AppConfig _config;
  final AppLogger _logger;
  final Dio _probeClient;

  /// Returns `null` when the backend is reachable, or the specific
  /// [NetworkException] describing why it wasn't.
  @override
  Future<NetworkException?> check() async {
    final Uri base = _config.apiBaseUrl;
    final Uri healthUri = Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: '/health/live',
    );
    try {
      final Response<Object?> response = await _probeClient.getUri<Object?>(
        healthUri,
      );
      _logger.debug('Backend reachability check succeeded', <String, Object?>{
        'url': healthUri.toString(),
        'statusCode': response.statusCode,
      });
      return null;
    } on DioException catch (error, stackTrace) {
      final NetworkException mapped = ErrorInterceptor.mapDioException(error);
      _logger.warning('Backend reachability check failed', <String, Object?>{
        'url': healthUri.toString(),
        'mappedException': mapped.runtimeType.toString(),
        'message': mapped.message,
        'technicalMessage': mapped.technicalMessage,
      });
      _logger.debug(stackTrace.toString());
      return mapped;
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Unexpected error during backend reachability check',
        error: error,
        stackTrace: stackTrace,
        context: <String, Object?>{'url': healthUri.toString()},
      );
      return UnknownNetworkException(technicalMessage: error.toString());
    }
  }
}
