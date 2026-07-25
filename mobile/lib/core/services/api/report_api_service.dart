import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_client.dart';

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
  DioReportApiService(this._client);

  final ApiClient _client;

  @override
  Future<Map<String, Object?>> getSummary({
    required String startDate,
    required String endDate,
  }) async {
    final Response<Map<String, Object?>> response =
        await _client.get<Map<String, Object?>>(
      '/reports/summary',
      queryParameters: <String, Object?>{
        'start_date': startDate,
        'end_date': endDate,
      },
    );
    return response.data ?? <String, Object?>{};
  }

  @override
  Future<List<Map<String, Object?>>> getOutstandingReport({
    String? search,
    String? sortBy,
  }) async {
    final Response<Object?> response = await _client.get<Object?>(
      '/reports/outstanding',
      queryParameters: <String, Object?>{
        if (search != null && search.isNotEmpty) 'search': search,
        if (sortBy != null && sortBy.isNotEmpty) 'sort_by': sortBy,
      },
    );
    if (response.data is List<Object?>) {
      return (response.data as List<Object?>)
          .whereType<Map<String, Object?>>()
          .toList();
    }
    return <Map<String, Object?>>[];
  }

  @override
  Future<Map<String, Object?>?> getCustomerLedger(String customerId) async {
    final Response<Map<String, Object?>> response =
        await _client.get<Map<String, Object?>>('/reports/ledger/$customerId');
    return response.data;
  }

  @override
  Future<List<Map<String, Object?>>> getCashSummary({
    required String startDate,
    required String endDate,
  }) async {
    final Response<Object?> response = await _client.get<Object?>(
      '/reports/cash-summary',
      queryParameters: <String, Object?>{
        'start_date': startDate,
        'end_date': endDate,
      },
    );
    if (response.data is List<Object?>) {
      return (response.data as List<Object?>)
          .whereType<Map<String, Object?>>()
          .toList();
    }
    return <Map<String, Object?>>[];
  }

  @override
  Future<List<Map<String, Object?>>> getCollectorPerformance({
    required String startDate,
    required String endDate,
  }) async {
    final Response<Object?> response = await _client.get<Object?>(
      '/reports/collector-performance',
      queryParameters: <String, Object?>{
        'start_date': startDate,
        'end_date': endDate,
      },
    );
    if (response.data is List<Object?>) {
      return (response.data as List<Object?>)
          .whereType<Map<String, Object?>>()
          .toList();
    }
    return <Map<String, Object?>>[];
  }
}
