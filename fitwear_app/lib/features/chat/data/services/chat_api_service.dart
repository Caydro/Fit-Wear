import 'package:dio/dio.dart';
import 'package:fit_wear/core/network/api_client.dart';
import 'package:fit_wear/core/network/api_response.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class ChatApiService {
  ChatApiService(this._client);

  final ApiClient _client;

  Future<ApiResponse> conversations(String? cursor, {CancelToken? cancelToken}) =>
      _client.get('/conversations', query: {'cursor': ?cursor}, cancelToken: cancelToken);

  Future<Map<String, dynamic>> conversation(String id) async =>
      (await _client.get('/conversations/$id')).dataAsMap;

  Future<Map<String, dynamic>> conversationForItem(String itemId) async =>
      (await _client.post('/items/$itemId/conversation')).dataAsMap;

  Future<ApiResponse> messages(String id, {String? before, CancelToken? cancelToken}) => _client
      .get('/conversations/$id/messages', query: {'before': ?before}, cancelToken: cancelToken);

  Future<Map<String, dynamic>> sendText(String id, String body) async =>
      (await _client.post('/conversations/$id/messages', data: {'body': body})).dataAsMap;

  Future<Map<String, dynamic>> sendPhoto(
    String id,
    String path, {
    void Function(double)? onProgress,
  }) async => (await _client.upload(
    '/conversations/$id/messages',
    data: FormData.fromMap({'photo': await MultipartFile.fromFile(path)}),
    onProgress: onProgress,
  )).dataAsMap;

  Future<void> markRead(String id) => _client.post('/conversations/$id/read');

  Future<void> typing(String id) => _client.post('/conversations/$id/typing');

  Future<int> unread() async =>
      ((await _client.get('/conversations/unread')).dataAsMap['unread'] as num).toInt();

  Future<void> block(String userId) => _client.post('/users/$userId/block');

  Future<void> unblock(String userId) => _client.delete('/users/$userId/block');

  Future<ApiResponse> notifications(String? cursor, {CancelToken? cancelToken}) =>
      _client.get('/me/notifications', query: {'cursor': ?cursor}, cancelToken: cancelToken);

  Future<int> markNotificationsRead(List<String>? ids) async =>
      ((await _client.post('/me/notifications/read', data: {'ids': ?ids})).dataAsMap['unread']
              as num)
          .toInt();

  Future<void> registerDevice(String token, String platform) =>
      _client.post('/me/devices', data: {'token': token, 'platform': platform});

  Future<void> unregisterDevice(String token) =>
      _client.delete('/me/devices', data: {'token': token});
}
