import 'package:fit_wear/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// Thin calls to the auth endpoints. Returns raw `data` maps.
@lazySingleton
class AuthApiService {
  AuthApiService(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> sendOtp(String phone) async => (await _client.post(
    '/auth/otp/send',
    data: {'phone': phone},
    authenticated: false,
  )).dataAsMap;

  Future<Map<String, dynamic>> verifyOtp(String phone, String code, String device) async =>
      (await _client.post(
        '/auth/otp/verify',
        data: {'phone': phone, 'code': code, 'device_name': device},
        authenticated: false,
      )).dataAsMap;

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String device,
    required String idempotencyKey,
  }) async => (await _client.post(
    '/auth/register',
    data: {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
      'device_name': device,
    },
    idempotencyKey: idempotencyKey,
    authenticated: false,
  )).dataAsMap;

  Future<Map<String, dynamic>> login(String email, String password, String device) async =>
      (await _client.post(
        '/auth/login',
        data: {'email': email, 'password': password, 'device_name': device},
        authenticated: false,
      )).dataAsMap;

  Future<Map<String, dynamic>> social({
    required String provider,
    required String idToken,
    required String device,
    String? nonce,
    String? name,
  }) async => (await _client.post(
    '/auth/social',
    data: {
      'provider': provider,
      'id_token': idToken,
      'device_name': device,
      'nonce': ?nonce,
      'name': ?name,
    },
    authenticated: false,
  )).dataAsMap;

  Future<void> forgotPassword(String email) =>
      _client.post('/auth/password/forgot', data: {'email': email}, authenticated: false);

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String code,
    required String password,
    required String device,
  }) async => (await _client.post(
    '/auth/password/reset',
    data: {
      'email': email,
      'code': code,
      'password': password,
      'password_confirmation': password,
      'device_name': device,
    },
    authenticated: false,
  )).dataAsMap;

  Future<Map<String, dynamic>> me() async => (await _client.get('/me')).dataAsMap;

  Future<void> logout() => _client.post('/auth/logout');
}
