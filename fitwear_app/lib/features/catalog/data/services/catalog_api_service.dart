import 'package:dio/dio.dart';
import 'package:fit_wear/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// The API's lookup lists: categories, sizes, colours, brands and so on.
@lazySingleton
class CatalogApiService {
  CatalogApiService(this._client);

  final ApiClient _client;

  Future<List<Map<String, dynamic>>> sizeSystems() async =>
      (await _client.get('/size-systems', authenticated: false)).dataAsList;

  Future<List<Map<String, dynamic>>> cities() async =>
      (await _client.get('/cities', authenticated: false)).dataAsList;

  Future<List<Map<String, dynamic>>> categories() async =>
      (await _client.get('/categories', authenticated: false)).dataAsList;

  Future<List<Map<String, dynamic>>> materials() async =>
      (await _client.get('/materials', authenticated: false)).dataAsList;

  Future<List<Map<String, dynamic>>> colors() async =>
      (await _client.get('/colors', authenticated: false)).dataAsList;

  Future<List<Map<String, dynamic>>> tags() async =>
      (await _client.get('/tags', authenticated: false)).dataAsList;

  Future<List<Map<String, dynamic>>> brands(String search, {CancelToken? cancelToken}) async =>
      (await _client.get(
        '/brands',
        query: {'search': search, 'per_page': 20},
        cancelToken: cancelToken,
        authenticated: false,
      )).dataAsList;
}
