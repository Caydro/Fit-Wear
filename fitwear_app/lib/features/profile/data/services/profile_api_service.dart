import 'package:dio/dio.dart';
import 'package:fit_wear/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// The API calls behind the member's own details.
@lazySingleton
class ProfileApiService {
  ProfileApiService(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> fields) async =>
      (await _client.put('/me', data: fields)).dataAsMap;

  Future<Map<String, dynamic>> uploadAvatar(String filePath) async => (await _client.post(
    '/me/avatar',
    data: FormData.fromMap({'avatar': await MultipartFile.fromFile(filePath)}),
  )).dataAsMap;

  Future<Map<String, dynamic>> deleteAvatar() async =>
      (await _client.delete('/me/avatar')).dataAsMap;

  Future<List<Map<String, dynamic>>> sizes() async => (await _client.get('/me/sizes')).dataAsList;

  Future<List<Map<String, dynamic>>> replaceSizes(List<Map<String, dynamic>> sizes) async =>
      (await _client.put('/me/sizes', data: {'sizes': sizes})).dataAsList;

  Future<List<Map<String, dynamic>>> addresses() async =>
      (await _client.get('/me/addresses')).dataAsList;

  Future<Map<String, dynamic>> createAddress(Map<String, dynamic> body, String key) async =>
      (await _client.post('/me/addresses', data: body, idempotencyKey: key)).dataAsMap;

  Future<Map<String, dynamic>> updateAddress(String id, Map<String, dynamic> body) async =>
      (await _client.put('/me/addresses/$id', data: body)).dataAsMap;

  Future<void> deleteAddress(String id) => _client.delete('/me/addresses/$id');

  Future<Map<String, dynamic>> legal(String slug) async =>
      (await _client.get('/legal/$slug', authenticated: false)).dataAsMap;

  Future<Map<String, dynamic>> acceptConsents(List<Map<String, dynamic>> documents) async =>
      (await _client.post('/me/consents', data: {'documents': documents})).dataAsMap;

  Future<Map<String, dynamic>> sendPhoneCode(String phone) async =>
      (await _client.post('/me/phone', data: {'phone': phone})).dataAsMap;

  Future<Map<String, dynamic>> verifyPhone(String phone, String code) async =>
      (await _client.post('/me/phone/verify', data: {'phone': phone, 'code': code})).dataAsMap;

  Future<void> deleteAccount({String? password}) =>
      _client.delete('/me', data: {'confirm': true, 'password': ?password});

  Future<Map<String, dynamic>> requestExport() async =>
      (await _client.post('/me/export')).dataAsMap;

  Future<Map<String, dynamic>?> export() async =>
      (await _client.get('/me/export')).data as Map<String, dynamic>?;
}
