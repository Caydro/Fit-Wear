import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';

/// Everything the app can do in chats.
abstract interface class ChatRepository {
  Future<Result<CursorPage<Conversation>>> conversations(
    String? cursor, {
    CancelToken? cancelToken,
  });
  Future<Result<Conversation>> conversation(String id);

  /// Opens (or reuses) the chat with the owner of [itemId].
  Future<Result<Conversation>> conversationForItem(String itemId);

  /// Newest first; [before] is the oldest message id already shown.
  Future<Result<CursorPage<ChatMessage>>> messages(
    String id, {
    String? before,
    CancelToken? cancelToken,
  });

  Future<Result<ChatMessage>> sendText(String id, String body);
  Future<Result<ChatMessage>> sendPhoto(String id, String path);
  Future<Result<void>> markRead(String id);
  Future<Result<void>> typing(String id);
  Future<Result<int>> unreadCount();

  /// Where to start looking for a meeting place: roughly between the two members.
  Future<Result<PlaceIdeas>> meetingIdeas(String id);

  /// [idempotencyKey] makes a retried suggestion count once.
  Future<Result<MeetingUpdate>> proposeMeeting(
    String id,
    PickedLocation place, {
    required String idempotencyKey,
  });
  Future<Result<MeetingUpdate>> acceptMeeting(String id, String placeId);

  /// Declines, withdraws or unpins, depending on who asks and whether it was agreed.
  Future<Result<MeetingUpdate>> closeMeeting(String id, String placeId);

  Future<Result<void>> block(String userId);
  Future<Result<void>> unblock(String userId);
}

/// The member's notification list and unread count.
abstract interface class NotificationsRepository {
  Future<Result<CursorPage<AppNotification>>> list(String? cursor, {CancelToken? cancelToken});

  /// Marks [ids] (or everything) as read; returns what is still unread.
  Future<Result<int>> markRead({List<String>? ids});

  /// Unread count from the first page's meta (cheap badge refresh).
  Future<Result<int>> unreadCount();
}
