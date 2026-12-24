import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/network/resilience/debouncer.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/domain/repositories/chat_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// S39 inbox: chats by latest activity, refreshed live.
class InboxViewModel extends PagedListViewModel<Conversation> {
  InboxViewModel(this._chat, RealtimeClient realtime, {String? myUserId}) {
    if (myUserId != null) {
      _subscription = realtime.channel('users.$myUserId').listen((event) {
        if (event.name == 'message.sent' || event.name == 'deal.updated') {
          _debouncer(() => unawaited(reloadQuietly()));
        }
      });
    }
  }

  final ChatRepository _chat;
  final _debouncer = Debouncer(const Duration(milliseconds: 500));
  StreamSubscription<RealtimeEvent>? _subscription;

  @override
  Future<Result<CursorPage<Conversation>>> fetchPage(String? cursor, CancelToken cancelToken) =>
      _chat.conversations(cursor, cancelToken: cancelToken);

  @override
  Object idOf(Conversation item) => item.id;

  /// Opening a chat reads it.
  void markOpened(String id) {
    for (final conversation in state.items) {
      if (conversation.id == id && conversation.unreadCount > 0) {
        replaceWhere((c) => c.id == id, conversation.copyWith(unreadCount: 0));
      }
    }
  }

  @override
  Future<void> close() async {
    _debouncer.dispose();
    await _subscription?.cancel();
    await super.close();
  }
}

/// S42 notification centre.
class NotificationsViewModel extends PagedListViewModel<AppNotification> {
  NotificationsViewModel(this._notifications, this._badges);

  final NotificationsRepository _notifications;
  final BadgesViewModel _badges;

  @override
  Future<Result<CursorPage<AppNotification>>> fetchPage(String? cursor, CancelToken cancelToken) =>
      _notifications.list(cursor, cancelToken: cancelToken);

  @override
  Object idOf(AppNotification item) => item.id;

  Future<void> open(AppNotification notification) async {
    if (notification.isRead) return;
    replaceWhere((n) => n.id == notification.id, notification.markRead());
    final result = await _notifications.markRead(ids: [notification.id]);
    if (result case Ok(:final value)) _badges.setNotifications(value);
  }

  Future<void> markAllRead() async {
    if (state.items.every((n) => n.isRead)) return;
    for (final n in state.items.where((n) => !n.isRead)) {
      replaceWhere((x) => x.id == n.id, n.markRead());
    }
    final result = await _notifications.markRead();
    if (result case Ok(:final value)) _badges.setNotifications(value);
  }
}

/// The unread numbers on the Inbox tab and the bell.
class BadgesState extends Equatable {
  const BadgesState({this.unreadMessages = 0, this.unreadNotifications = 0});

  final int unreadMessages;
  final int unreadNotifications;

  BadgesState copyWith({int? unreadMessages, int? unreadNotifications}) => BadgesState(
    unreadMessages: unreadMessages ?? this.unreadMessages,
    unreadNotifications: unreadNotifications ?? this.unreadNotifications,
  );

  @override
  List<Object?> get props => [unreadMessages, unreadNotifications];
}

/// Unread counts for the tab and bell badges. One per app; follows the session.
@lazySingleton
class BadgesViewModel extends Cubit<BadgesState> {
  BadgesViewModel(this._chat, this._notifications, this._realtime, AuthRepository auth)
    : super(const BadgesState()) {
    _authSubscription = auth.userChanges.listen(_onUser);
    _onUser(auth.currentUser);
  }

  final ChatRepository _chat;
  final NotificationsRepository _notifications;
  final RealtimeClient _realtime;
  late final StreamSubscription<AppUser?> _authSubscription;
  StreamSubscription<RealtimeEvent>? _liveSubscription;
  final _debouncer = Debouncer(const Duration(milliseconds: 700));

  void _onUser(AppUser? user) {
    unawaited(_liveSubscription?.cancel());
    _liveSubscription = null;
    if (user == null) {
      emit(const BadgesState());
      return;
    }
    _liveSubscription = _realtime
        .channel('users.${user.id}')
        .listen((_) => _debouncer(() => unawaited(refresh())));
    unawaited(refresh());
  }

  Future<void> refresh() async {
    final results = await Future.wait([_chat.unreadCount(), _notifications.unreadCount()]);
    if (isClosed) return;
    emit(
      state.copyWith(
        unreadMessages: results[0].valueOrNull ?? state.unreadMessages,
        unreadNotifications: results[1].valueOrNull ?? state.unreadNotifications,
      ),
    );
  }

  void setNotifications(int unread) => emit(state.copyWith(unreadNotifications: unread));

  @override
  Future<void> close() async {
    _debouncer.dispose();
    await _authSubscription.cancel();
    await _liveSubscription?.cancel();
    await super.close();
  }
}
