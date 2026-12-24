import 'package:dio/dio.dart';
import 'package:fit_wear/core/network/api_client.dart';
import 'package:fit_wear/core/network/api_response.dart';
import 'package:injectable/injectable.dart';

/// The API calls behind items and member profiles.
@lazySingleton
class ListingApiService {
  ListingApiService(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> create(Map<String, dynamic> body, String idempotencyKey) async =>
      (await _client.post('/items', data: body, idempotencyKey: idempotencyKey)).dataAsMap;

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> body) async =>
      (await _client.put('/items/$id', data: body)).dataAsMap;

  Future<Map<String, dynamic>> item(String id, {CancelToken? cancelToken}) async =>
      (await _client.get('/items/$id', cancelToken: cancelToken)).dataAsMap;

  Future<Map<String, dynamic>> publish(String id) async =>
      (await _client.post('/items/$id/publish')).dataAsMap;

  Future<Map<String, dynamic>> setStatus(String id, String status) async =>
      (await _client.patch('/items/$id/status', data: {'status': status})).dataAsMap;

  Future<void> delete(String id) => _client.delete('/items/$id');

  Future<Map<String, dynamic>> uploadPhoto(
    String id,
    String filePath, {
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
  }) async => (await _client.upload(
    '/items/$id/photos',
    data: FormData.fromMap({'photo': await MultipartFile.fromFile(filePath)}),
    onProgress: onProgress,
    cancelToken: cancelToken,
  )).dataAsMap;

  Future<void> deletePhoto(String id, int photoId) => _client.delete('/items/$id/photos/$photoId');

  Future<List<Map<String, dynamic>>> reorderPhotos(String id, List<int> ids) async =>
      (await _client.put('/items/$id/photos/order', data: {'ids': ids})).dataAsList;

  Future<ApiResponse> myItems(String status, String? cursor, {CancelToken? cancelToken}) => _client
      .get('/me/items', query: {'status': status, 'cursor': ?cursor}, cancelToken: cancelToken);

  Future<Map<String, dynamic>> user(String id) async =>
      (await _client.get('/users/$id', authenticated: false)).dataAsMap;

  Future<ApiResponse> userItems(String id, String? cursor, {CancelToken? cancelToken}) =>
      _client.get(
        '/users/$id/items',
        query: {'cursor': ?cursor},
        cancelToken: cancelToken,
        authenticated: false,
      );

  Future<Map<String, dynamic>> feePreview(int priceMinor, {CancelToken? cancelToken}) async =>
      (await _client.get(
        '/fees/preview',
        query: {'price_minor': priceMinor},
        cancelToken: cancelToken,
      )).dataAsMap;
}
