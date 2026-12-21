import 'package:dio/dio.dart';
import 'package:fit_wear/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// Places go through our API so the Google key never ships in the app.
@lazySingleton
class PlacesApiService {
  PlacesApiService(this._client);

  final ApiClient _client;

  Future<List<Map<String, dynamic>>> autocomplete(
    String query, {
    double? lat,
    double? lng,
    CancelToken? cancelToken,
  }) async => (await _client.get(
    '/places/autocomplete',
    query: {'q': query, 'lat': ?lat, 'lng': ?lng},
    cancelToken: cancelToken,
  )).dataAsList;

  Future<Map<String, dynamic>> details(String placeId) async =>
      (await _client.get('/places/${Uri.encodeComponent(placeId)}')).dataAsMap;

  Future<Map<String, dynamic>> reverseGeocode(
    double lat,
    double lng, {
    CancelToken? cancelToken,
  }) async => (await _client.get(
    '/places/reverse-geocode',
    query: {'lat': lat.toStringAsFixed(6), 'lng': lng.toStringAsFixed(6)},
    cancelToken: cancelToken,
  )).dataAsMap;
}
