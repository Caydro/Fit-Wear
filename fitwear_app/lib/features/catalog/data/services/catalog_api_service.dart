import 'package:fit_wear/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class CatalogApiService {
  CatalogApiService(this._client);

  final ApiClient _client;

  Future<List<Map<String, dynamic>>> sizeSystems() async =>
      (await _client.get('/size-systems', authenticated: false)).dataAsList;

  Future<List<Map<String, dynamic>>> cities() async =>
      (await _client.get('/cities', authenticated: false)).dataAsList;
}
