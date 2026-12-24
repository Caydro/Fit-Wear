import 'package:dio/dio.dart';
import 'package:fit_wear/core/network/api_client.dart';
import 'package:fit_wear/core/network/api_response.dart';
import 'package:injectable/injectable.dart';

/// The API calls behind search, the map, favourites and saved searches.
@lazySingleton
class DiscoveryApiService {
  DiscoveryApiService(this._client);

  final ApiClient _client;

  Future<ApiResponse> items(Map<String, dynamic> query, {CancelToken? cancelToken}) =>
      _client.get('/items', query: query, cancelToken: cancelToken);

  Future<Map<String, dynamic>> count(
    Map<String, dynamic> query, {
    CancelToken? cancelToken,
  }) async => (await _client.get('/items/count', query: query, cancelToken: cancelToken)).dataAsMap;

  Future<ApiResponse> map(Map<String, dynamic> query, {CancelToken? cancelToken}) =>
      _client.get('/items/map', query: query, cancelToken: cancelToken);

  Future<List<Map<String, dynamic>>> similar(String itemId) async =>
      (await _client.get('/items/$itemId/similar')).dataAsList;

  Future<List<Map<String, dynamic>>> suggestions(String q, {CancelToken? cancelToken}) async =>
      (await _client.get(
        '/search/suggestions',
        query: {'q': q},
        cancelToken: cancelToken,
      )).dataAsList;

  Future<Map<String, dynamic>> favorite(String itemId) async =>
      (await _client.post('/items/$itemId/favorite')).dataAsMap;

  Future<Map<String, dynamic>> unfavorite(String itemId) async =>
      (await _client.delete('/items/$itemId/favorite')).dataAsMap;

  Future<ApiResponse> favorites(String? cursor, {CancelToken? cancelToken}) =>
      _client.get('/me/favorites', query: {'cursor': ?cursor}, cancelToken: cancelToken);

  Future<List<Map<String, dynamic>>> savedSearches() async =>
      (await _client.get('/me/saved-searches')).dataAsList;

  Future<Map<String, dynamic>> createSavedSearch(String name, Map<String, dynamic> filters) async =>
      (await _client.post(
        '/me/saved-searches',
        data: {'name': name, 'filters': filters},
      )).dataAsMap;

  Future<Map<String, dynamic>> updateSavedSearch(String id, {required bool alertEnabled}) async =>
      (await _client.put(
        '/me/saved-searches/$id',
        data: {'alert_enabled': alertEnabled},
      )).dataAsMap;

  Future<void> deleteSavedSearch(String id) => _client.delete('/me/saved-searches/$id');
}
