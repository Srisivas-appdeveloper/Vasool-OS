import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_call_logger.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/services/app_logger.dart';

abstract interface class ReportApiService {
  Future<Map<String, Object?>> getSummary({
    required String startDate,
    required String endDate,
  });

  Future<List<Map<String, Object?>>> getOutstandingReport({
    String? search,
    String? sortBy,
  });

  Future<Map<String, Object?>?> getCustomerLedger(String customerId);

  Future<List<Map<String, Object?>>> getCashSummary({
    required String startDate,
    required String endDate,
  });

  Future<List<Map<String, Object?>>> getCollectorPerformance({
    required String startDate,
    required String endDate,
  });
}

final class DioReportApiService implements ReportApiService {
  DioReportApiService(this._client, this._logger);

  final ApiClient _client;
  final AppLogger _logger;

  @override
  Future<Map<String, Object?>> getSummary({
    required String startDate,
    required String endDate,
  }) => logApiCall(
    _logger,
    'GetReportSummary',
    () async {
      final Response<Map<String, Object?>> response =
          await _client.get<Map<String, Object?>>(
            '/reports/summary',
            queryParameters: <String, Object?>{
              'start_date': startDate,
              'end_date': endDate,
            },
          );
      final Object? payload = response.data?['data'] ?? response.data;
      if (payload is Map<String, Object?>) {
        return payload;
      }
      return response.data ?? <String, Object?>{};
    },
    context: <String, Object?>{'startDate': startDate, 'endDate': endDate},
  );

  @override
  Future<List<Map<String, Object?>>> getOutstandingReport({
    String? search,
    String? sortBy,
  }) => logApiCall(
    _logger,
    'GetOutstandingReport',
    () async {
      final Response<Object?> response = await _client.get<Object?>(
        '/reports/outstanding',
        queryParameters: <String, Object?>{
          if (search != null && search.isNotEmpty) 'search': search,
          if (sortBy != null && sortBy.isNotEmpty) 'sort_by': sortBy,
        },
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

  @override
  Future<Map<String, Object?>?> getCustomerLedger(String customerId) =>
      logApiCall(
        _logger,
        'GetCustomerLedger',
        () async {
          final Response<Map<String, Object?>> response = await _client
              .get<Map<String, Object?>>('/reports/ledger/$customerId');
          final Object? payload = response.data?['data'] ?? response.data;
          if (payload is Map<String, Object?>) {
            return payload;
          }
          return response.data;
        },
        context: <String, Object?>{'customerId': customerId},
      );

  @override
  Future<List<Map<String, Object?>>> getCashSummary({
    required String startDate,
    required String endDate,
  }) => logApiCall(
    _logger,
    'GetCashSummary',
    () async {
      final Response<Object?> response = await _client.get<Object?>(
        '/reports/cash-summary',
        queryParameters: <String, Object?>{
          'start_date': startDate,
          'end_date': endDate,
        },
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
    context: <String, Object?>{'startDate': startDate, 'endDate': endDate},
  );

  @override
  Future<List<Map<String, Object?>>> getCollectorPerformance({
    required String startDate,
    required String endDate,
  }) => logApiCall(
    _logger,
    'GetCollectorPerformance',
    () async {
      final Response<Object?> response = await _client.get<Object?>(
        '/reports/collector-performance',
        queryParameters: <String, Object?>{
          'start_date': startDate,
          'end_date': endDate,
        },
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
    context: <String, Object?>{'startDate': startDate, 'endDate': endDate},
  );
}
