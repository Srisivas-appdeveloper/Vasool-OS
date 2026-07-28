import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_call_logger.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/services/app_logger.dart';

abstract interface class DashboardApiService {
  Future<Map<String, Object?>> getSummary();

  Future<List<Map<String, Object?>>> getRecentActivity();
}

final class DioDashboardApiService implements DashboardApiService {
  DioDashboardApiService(this._client, this._logger);

  final ApiClient _client;
  final AppLogger _logger;

  @override
  Future<Map<String, Object?>> getSummary() => logApiCall(
    _logger,
    'GetDashboardSummary',
    () async {
      final Response<Map<String, Object?>> response =
          await _client.get<Map<String, Object?>>('/dashboard/summary');
      final Object? payload = response.data?['data'] ?? response.data;
      if (payload is Map<String, Object?>) {
        return payload;
      }
      return response.data ?? <String, Object?>{};
    },
  );

  @override
  Future<List<Map<String, Object?>>> getRecentActivity() => logApiCall(
    _logger,
    'GetRecentActivity',
    () async {
      final Response<Object?> response = await _client.get<Object?>(
        '/dashboard/activity',
      );
      Object? payload = response.data;
      if (payload is Map<String, Object?> && payload.containsKey('data')) {
        payload = payload['data'];
      }
      if (payload is List<Object?>) {
        return payload.whereType<Map<String, Object?>>().toList();
      }
      return <Map<String, Object?>>[];
    },
  );
}
