import 'package:dio/dio.dart';
import 'package:fit_wear/core/network/api_client.dart';
import 'package:fit_wear/core/network/api_response.dart';
import 'package:injectable/injectable.dart';

/// The API calls behind deals and reviews.
@lazySingleton
class DealsApiService {
  DealsApiService(this._client);

  final ApiClient _client;

  Future<ApiResponse> list({
    String? role,
    String? state,
    String? cursor,
    CancelToken? cancelToken,
  }) => _client.get(
    '/deals',
    query: {'role': ?role, 'state': ?state, 'cursor': ?cursor},
    cancelToken: cancelToken,
  );

  Future<Map<String, dynamic>> show(String id, {CancelToken? cancelToken}) async =>
      (await _client.get('/deals/$id', cancelToken: cancelToken)).dataAsMap;

  Future<Map<String, dynamic>> open(
    String itemId,
    Map<String, dynamic> body, {
    required String idempotencyKey,
  }) async => (await _client.post(
    '/items/$itemId/deals',
    data: body,
    idempotencyKey: idempotencyKey,
  )).dataAsMap;

  Future<Map<String, dynamic>> action(
    String id,
    String action, [
    Map<String, dynamic>? body,
  ]) async => (await _client.post('/deals/$id/$action', data: body)).dataAsMap;

  Future<Map<String, dynamic>> review(String id, int rating, String? comment) async =>
      (await _client.post(
        '/deals/$id/review',
        data: {
          'rating': rating,
          if (comment != null && comment.trim().isNotEmpty) 'comment': comment.trim(),
        },
      )).dataAsMap;

  Future<ApiResponse> userReviews(String userId, String? cursor, {CancelToken? cancelToken}) =>
      _client.get('/users/$userId/reviews', query: {'cursor': ?cursor}, cancelToken: cancelToken);
}
