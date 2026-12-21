import 'package:fit_wear/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class ConfigApiService {
  ConfigApiService(this._client);

  final ApiClient _client;

  /// Raw `data` object of `GET /config` (kept raw so it can be cached as-is).
  Future<Map<String, dynamic>> fetchConfig() async =>
      (await _client.get('/config', authenticated: false)).dataAsMap;
}
