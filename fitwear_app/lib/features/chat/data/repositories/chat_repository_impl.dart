import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/features/chat/data/services/chat_api_service.dart';
import 'package:fit_wear/features/chat/data/services/chat_mappers.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/domain/repositories/chat_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ChatRepository)
class ChatRepositoryImpl with RepositoryGuard implements ChatRepository {
  ChatRepositoryImpl(this._api, this.errorMapper);

  final ChatApiService _api;

  @override
  final ErrorMapper errorMapper;

  @override
  Future<Result<CursorPage<Conversation>>> conversations(
    String? cursor, {
    CancelToken? cancelToken,
  }) => guard(() async {
    final response = await _api.conversations(cursor, cancelToken: cancelToken);
    return CursorPage(
      items: response.dataAsList.map(ChatMappers.conversation).toList(),
      nextCursor: response.meta?['next_cursor'] as String?,
    );
  });

  @override
  Future<Result<Conversation>> conversation(String id) =>
      guard(() async => ChatMappers.conversation(await _api.conversation(id)));

  @override
  Future<Result<Conversation>> conversationForItem(String itemId) =>
      guard(() async => ChatMappers.conversation(await _api.conversationForItem(itemId)));

  @override
  Future<Result<CursorPage<ChatMessage>>> messages(
    String id, {
    String? before,
    CancelToken? cancelToken,
  }) => guard(() async {
    final response = await _api.messages(id, before: before, cancelToken: cancelToken);
    return CursorPage(
      items: response.dataAsList.map(ChatMappers.message).toList(),
      nextCursor: response.meta?['next_cursor'] as String?,
    );
  });

  @override
  Future<Result<ChatMessage>> sendText(String id, String body) =>
      guard(() async => ChatMappers.message(await _api.sendText(id, body)));

  @override
  Future<Result<ChatMessage>> sendPhoto(String id, String path) =>
      guard(() async => ChatMappers.message(await _api.sendPhoto(id, path)));

  @override
  Future<Result<void>> markRead(String id) => guard(() => _api.markRead(id));

  @override
  Future<Result<void>> typing(String id) => guard(() => _api.typing(id));

  @override
  Future<Result<int>> unreadCount() => guard(_api.unread);

  @override
  Future<Result<void>> block(String userId) => guard(() => _api.block(userId));

  @override
  Future<Result<void>> unblock(String userId) => guard(() => _api.unblock(userId));
}

@LazySingleton(as: NotificationsRepository)
class NotificationsRepositoryImpl with RepositoryGuard implements NotificationsRepository {
  NotificationsRepositoryImpl(this._api, this.errorMapper);

  final ChatApiService _api;

  @override
  final ErrorMapper errorMapper;

  @override
  Future<Result<CursorPage<AppNotification>>> list(String? cursor, {CancelToken? cancelToken}) =>
      guard(() async {
        final response = await _api.notifications(cursor, cancelToken: cancelToken);
        return CursorPage(
          items: response.dataAsList.map(ChatMappers.notification).toList(),
          nextCursor: response.meta?['next_cursor'] as String?,
        );
      });

  @override
  Future<Result<int>> markRead({List<String>? ids}) => guard(() => _api.markNotificationsRead(ids));

  @override
  Future<Result<int>> unreadCount() =>
      guard(() async => ((await _api.notifications(null)).meta?['unread'] as num?)?.toInt() ?? 0);
}
