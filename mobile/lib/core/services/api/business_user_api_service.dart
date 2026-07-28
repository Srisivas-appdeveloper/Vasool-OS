import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_call_logger.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/services/app_logger.dart';

abstract interface class BusinessUserApiService {
  Future<List<Map<String, Object?>>> getUsers();

  Future<Map<String, Object?>> createUser(Map<String, Object?> payload);

  Future<Map<String, Object?>> updateUser(
    String id,
    Map<String, Object?> payload,
  );

  Future<Map<String, Object?>> resetPassword(
    String id,
    Map<String, Object?> payload,
  );
}

final class DioBusinessUserApiService implements BusinessUserApiService {
  DioBusinessUserApiService(this._client, this._logger);

  final ApiClient _client;
  final AppLogger _logger;

  @override
  Future<List<Map<String, Object?>>> getUsers() => logApiCall(
    _logger,
    'GetUsers',
    () async {
      final Response<Object?> response = await _client.get<Object?>('/users');
      final Object? payload = _payload(response.data)['items'];
      if (payload is List<Object?>) {
        return payload.whereType<Map<String, Object?>>().toList();
      }
      return <Map<String, Object?>>[];
    },
  );

  @override
  Future<Map<String, Object?>> createUser(
    Map<String, Object?> payload,
  ) => logApiCall(
    _logger,
    'CreateBusinessUser',
    () async {
      final Response<Object?> response = await _client.post<Object?>(
        '/users',
        data: payload,
      );
      return _payload(response.data);
    },
  );

  @override
  Future<Map<String, Object?>> updateUser(
    String id,
    Map<String, Object?> payload,
  ) => logApiCall(
    _logger,
    'UpdateBusinessUser',
    () async {
      final Response<Object?> response = await _client.put<Object?>(
        '/users/$id',
        data: payload,
      );
      return _payload(response.data);
    },
    context: <String, Object?>{'id': id},
  );

  @override
  Future<Map<String, Object?>> resetPassword(
    String id,
    Map<String, Object?> payload,
  ) => logApiCall(
    _logger,
    'ResetBusinessUserPassword',
    () async {
      final Response<Object?> response = await _client.post<Object?>(
        '/users/$id/reset-password',
        data: payload,
      );
      return _payload(response.data);
    },
    context: <String, Object?>{'id': id},
  );

  /// Every real endpoint wraps its body in `{"data": ..., "request_id": ...}`
  /// ([ApiResponse] on the backend) — there is no global response
  /// interceptor unwrapping this, so every service unwraps it itself (see
  /// `ApiAuthenticationRemoteDataSource._payload` for the same pattern).
  Map<String, Object?> _payload(Object? value) {
    if (value is! Map<String, Object?>) {
      throw const FormatException('Expected a user object.');
    }
    final Object? nested = value['data'];
    if (nested == null) {
      return value;
    }
    if (nested is! Map<String, Object?>) {
      throw const FormatException('Expected data to be an object.');
    }
    return nested;
  }
}
