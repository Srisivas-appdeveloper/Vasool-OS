import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_client.dart';

abstract interface class DashboardApiService {
  Future<Map<String, Object?>> getSummary();

  Future<List<Map<String, Object?>>> getRecentActivity();
}

final class DioDashboardApiService implements DashboardApiService {
  DioDashboardApiService(this._client);

  final ApiClient _client;

  @override
  Future<Map<String, Object?>> getSummary() async {
    final Response<Map<String, Object?>> response =
        await _client.get<Map<String, Object?>>('/dashboard/summary');
    return response.data ?? <String, Object?>{};
  }

  @override
  Future<List<Map<String, Object?>>> getRecentActivity() async {
    final Response<Object?> response =
        await _client.get<Object?>('/dashboard/activity');
    if (response.data is List<Object?>) {
      return (response.data as List<Object?>)
          .whereType<Map<String, Object?>>()
          .toList();
    }
    return <Map<String, Object?>>[];
  }
}
