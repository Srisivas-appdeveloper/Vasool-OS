import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_client.dart';

abstract interface class CollectionApiService {
  Future<List<Map<String, Object?>>> getCollections({
    int page = 1,
    int pageSize = 100,
    String? customerId,
    String? date,
  });

  Future<Map<String, Object?>?> getCollectionById(String id);

  Future<Map<String, Object?>> createCollection(Map<String, Object?> payload);

  Future<Map<String, Object?>> updateCollection(
    String id,
    Map<String, Object?> payload,
  );

  Future<Map<String, Object?>> recordPayment(
    String collectionId,
    Map<String, Object?> payload,
  );
}

final class DioCollectionApiService implements CollectionApiService {
  DioCollectionApiService(this._client);

  final ApiClient _client;

  @override
  Future<List<Map<String, Object?>>> getCollections({
    int page = 1,
    int pageSize = 100,
    String? customerId,
    String? date,
  }) async {
    final Response<Object?> response = await _client.get<Object?>(
      '/collections',
      queryParameters: <String, Object?>{
        'page': page,
        'page_size': pageSize,
        if (customerId != null && customerId.isNotEmpty)
          'customer_id': customerId,
        if (date != null && date.isNotEmpty) 'date': date,
      },
    );
    if (response.data is List<Object?>) {
      return (response.data as List<Object?>)
          .whereType<Map<String, Object?>>()
          .toList();
    }
    if (response.data is Map<String, Object?>) {
      final Object? items = (response.data as Map<String, Object?>)['items'];
      if (items is List<Object?>) {
        return items.whereType<Map<String, Object?>>().toList();
      }
    }
    return <Map<String, Object?>>[];
  }

  @override
  Future<Map<String, Object?>?> getCollectionById(String id) async {
    final Response<Map<String, Object?>> response =
        await _client.get<Map<String, Object?>>('/collections/$id');
    return response.data;
  }

  @override
  Future<Map<String, Object?>> createCollection(
    Map<String, Object?> payload,
  ) async {
    final Response<Map<String, Object?>> response =
        await _client.post<Map<String, Object?>>('/collections', data: payload);
    return response.data ?? <String, Object?>{};
  }

  @override
  Future<Map<String, Object?>> updateCollection(
    String id,
    Map<String, Object?> payload,
  ) async {
    final Response<Map<String, Object?>> response =
        await _client.put<Map<String, Object?>>(
      '/collections/$id',
      data: payload,
    );
    return response.data ?? <String, Object?>{};
  }

  @override
  Future<Map<String, Object?>> recordPayment(
    String collectionId,
    Map<String, Object?> payload,
  ) async {
    final Response<Map<String, Object?>> response =
        await _client.post<Map<String, Object?>>(
      '/collections/$collectionId/payments',
      data: payload,
    );
    return response.data ?? <String, Object?>{};
  }
}
