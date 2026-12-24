import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/core/utils/idempotency_key.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/chat/data/services/chat_mappers.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/domain/repositories/chat_repository.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Everything the chat page shows.
class ChatState extends Equatable {
  const ChatState({
    this.status = LoadStatus.loading,
    this.conversation,
    this.messages = const [],
    this.hasMore = false,
    this.isLoadingOlder = false,
    this.failure,
    this.otherTyping = false,
    this.isMeetingBusy = false,
    this.firstUnreadId,
    this.actionFailure,
    this.effectId = 0,
  });

  final LoadStatus status;
  final Conversation? conversation;

  /// Newest first, which suits a reversed list.
  final List<ChatMessage> messages;
  final bool hasMore;
  final bool isLoadingOlder;
  final Failure? failure;
  final bool otherTyping;

  /// A meeting-place suggestion or answer is on its way.
  final bool isMeetingBusy;

  /// Oldest message the member hadn't read when the chat opened.
  final String? firstUnreadId;

  /// A send or block that failed, shown once.
  final Failure? actionFailure;
  final int effectId;

  ChatState copyWith({
    LoadStatus? status,
    Conversation? conversation,
    List<ChatMessage>? messages,
    bool? hasMore,
    bool? isLoadingOlder,
    Failure? failure,
    bool? otherTyping,
    bool? isMeetingBusy,
    String? firstUnreadId,
    Failure? actionFailure,
    bool newEffect = false,
  }) => ChatState(
    status: status ?? this.status,
    conversation: conversation ?? this.conversation,
    messages: messages ?? this.messages,
    hasMore: hasMore ?? this.hasMore,
    isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
    failure: failure,
    otherTyping: otherTyping ?? this.otherTyping,
    isMeetingBusy: isMeetingBusy ?? this.isMeetingBusy,
    firstUnreadId: firstUnreadId ?? this.firstUnreadId,
    actionFailure: newEffect ? actionFailure : null,
    effectId: newEffect ? effectId + 1 : effectId,
  );

  @override
  List<Object?> get props => [
    status,
    conversation,
    messages,
    hasMore,
    isLoadingOlder,
    failure,
    otherTyping,
    isMeetingBusy,
    firstUnreadId,
    actionFailure,
    effectId,
  ];
}

/// S40 one chat. Live over realtime; while the socket is down it checks for new
/// messages every few seconds instead, so nothing is missed.
class ChatViewModel extends Cubit<ChatState> {
  ChatViewModel(
    this._chat,
    this._realtime, {
    required this.myUserId,
    this.conversationId = '',
    this.itemId,
    Duration? pollInterval,
    Duration? typingTimeout,
    Duration? typingThrottle,
  }) : _pollInterval = pollInterval ?? const Duration(seconds: 15),
       _typingTimeout = typingTimeout ?? const Duration(seconds: 4),
       _typingThrottle = typingThrottle ?? const Duration(seconds: 3),
       super(const ChatState());

  final ChatRepository _chat;
  final RealtimeClient _realtime;

  /// Known when opened from the inbox; resolved from [itemId] when opened from an item.
  String conversationId;
  final String? itemId;
  final String? myUserId;
  final Duration _pollInterval;
  final Duration _typingTimeout;
  final Duration _typingThrottle;

  final _subscriptions = <StreamSubscription<Object?>>[];
  CancelToken? _cancelToken;
  Timer? _pollTimer;
  Timer? _typingTimer;
  DateTime? _lastTypingSent;
  int _localCounter = 0;

  Future<void> start() async {
    _cancelToken = CancelToken();
    final item = itemId;
    if (conversationId.isEmpty && item != null) {
      final opened = await _chat.conversationForItem(item);
      if (isClosed) return;
      switch (opened) {
        case Ok(:final value):
          conversationId = value.id;
        case Err(:final failure):
          emit(state.copyWith(status: LoadStatus.failure, failure: failure));
          return;
      }
    }
    final conversationFuture = _chat.conversation(conversationId);
    final page = await _chat.messages(conversationId, cancelToken: _cancelToken);
    final conversation = await conversationFuture;
    if (isClosed) return;
    switch ((conversation, page)) {
      case (Ok(value: final c), Ok(value: final p)):
        emit(
          state.copyWith(
            status: LoadStatus.ready,
            conversation: c,
            messages: p.items,
            hasMore: p.nextCursor != null,
            firstUnreadId: _firstUnread(p.items, c.unreadCount),
          ),
        );
        unawaited(_chat.markRead(conversationId));
        _listen();
      case (Err(:final failure), _) || (_, Err(:final failure)):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }

  /// [messages] newest first. Null when everything was read, or when the unread ones go back
  /// further than this page.
  String? _firstUnread(List<ChatMessage> messages, int unread) => unread < 1
      ? null
      : messages.where((m) => !m.isMine(myUserId)).elementAtOrNull(unread - 1)?.id;

  Future<void> retry() async {
    emit(state.copyWith(status: LoadStatus.loading));
    await start();
  }

  Future<void> loadOlder() async {
    if (state.isLoadingOlder || !state.hasMore || state.messages.isEmpty) return;
    emit(state.copyWith(isLoadingOlder: true));
    final oldest = state.messages.lastWhere(
      (m) => m.sendState == SendState.sent,
      orElse: () => state.messages.last,
    );
    final result = await _chat.messages(
      conversationId,
      before: oldest.id,
      cancelToken: _cancelToken,
    );
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        final known = state.messages.map((m) => m.id).toSet();
        emit(
          state.copyWith(
            isLoadingOlder: false,
            messages: [...state.messages, ...value.items.where((m) => known.add(m.id))],
            hasMore: value.nextCursor != null,
          ),
        );
      case Err():
        emit(state.copyWith(isLoadingOlder: false));
    }
  }

  Future<void> sendText(String text) async {
    final body = text.trim();
    if (body.isEmpty || !_canSend) return;
    await _send(
      ChatMessage(
        id: _localId(),
        conversationId: conversationId,
        type: MessageType.text,
        senderId: myUserId,
        body: body,
        createdAt: DateTime.now(),
        sendState: SendState.sending,
      ),
      () => _chat.sendText(conversationId, body),
    );
  }

  Future<void> sendPhoto(String path) async {
    if (!_canSend) return;
    await _send(
      ChatMessage(
        id: _localId(),
        conversationId: conversationId,
        type: MessageType.photo,
        senderId: myUserId,
        localPhotoPath: path,
        createdAt: DateTime.now(),
        sendState: SendState.sending,
      ),
      () => _chat.sendPhoto(conversationId, path),
    );
  }

  /// Tries a failed message again.
  Future<void> resend(ChatMessage failed) async {
    if (failed.sendState != SendState.failed) return;
    _replace(failed.id, failed.copyWith(sendState: SendState.sending));
    final call = failed.type == MessageType.photo && failed.localPhotoPath != null
        ? () => _chat.sendPhoto(conversationId, failed.localPhotoPath!)
        : () => _chat.sendText(conversationId, failed.body ?? '');
    await _deliver(failed, call);
  }

  void discard(ChatMessage failed) =>
      emit(state.copyWith(messages: state.messages.where((m) => m.id != failed.id).toList()));

  /// Lets the other member see "typing...", at most once every few seconds.
  void typing() {
    final now = DateTime.now();
    final last = _lastTypingSent;
    if (last != null && now.difference(last) < _typingThrottle) return;
    _lastTypingSent = now;
    unawaited(_chat.typing(conversationId));
  }

  Future<void> setBlocked({required bool blocked}) async {
    final conversation = state.conversation;
    if (conversation == null) return;
    final result = blocked
        ? await _chat.block(conversation.otherParty.id)
        : await _chat.unblock(conversation.otherParty.id);
    if (isClosed) return;
    switch (result) {
      case Ok():
        emit(state.copyWith(conversation: conversation.copyWith(isBlocked: blocked)));
      case Err(:final failure):
        emit(state.copyWith(actionFailure: failure, newEffect: true));
    }
  }

  /// Suggests [place] to the other member.
  Future<void> proposeMeeting(PickedLocation place) {
    final key = newIdempotencyKey();
    return _meeting(() => _chat.proposeMeeting(conversationId, place, idempotencyKey: key));
  }

  Future<void> acceptMeeting(MeetingPlace place) =>
      _meeting(() => _chat.acceptMeeting(conversationId, place.id));

  /// Declines, withdraws or unpins.
  Future<void> closeMeeting(MeetingPlace place) =>
      _meeting(() => _chat.closeMeeting(conversationId, place.id));

  Future<void> _meeting(Future<Result<MeetingUpdate>> Function() call) async {
    if (state.isMeetingBusy || !_canSend) return;
    emit(state.copyWith(isMeetingBusy: true));
    final result = await call();
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(isMeetingBusy: false, conversation: value.conversation));
        _merge([value.message]);
      case Err(:final failure):
        emit(state.copyWith(isMeetingBusy: false, actionFailure: failure, newEffect: true));
        // Most likely the other member just changed it: show what is true now.
        await _refreshHeader();
    }
  }

  bool get _canSend =>
      state.status == LoadStatus.ready && !(state.conversation?.isBlocked ?? false);

  String _localId() => 'local-${DateTime.now().microsecondsSinceEpoch}-${_localCounter++}';

  Future<void> _send(ChatMessage pending, Future<Result<ChatMessage>> Function() call) async {
    emit(state.copyWith(messages: [pending, ...state.messages]));
    await _deliver(pending, call);
  }

  Future<void> _deliver(ChatMessage pending, Future<Result<ChatMessage>> Function() call) async {
    final result = await call();
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        // The realtime copy may already be on screen: keep one.
        final alreadyShown = state.messages.any((m) => m.id == value.id);
        emit(
          state.copyWith(
            messages: [
              for (final m in state.messages)
                if (m.id != pending.id) m else if (!alreadyShown) value,
            ],
          ),
        );
      case Err(:final failure):
        _replace(pending.id, pending.copyWith(sendState: SendState.failed));
        emit(state.copyWith(actionFailure: failure, newEffect: true));
    }
  }

  void _replace(String id, ChatMessage message) =>
      emit(state.copyWith(messages: state.messages.map((m) => m.id == id ? message : m).toList()));

  void _listen() {
    _subscriptions
      ..add(_realtime.channel('conversations.$conversationId').listen(_onEvent))
      ..add(
        _realtime.states.listen((s) {
          if (s == RealtimeState.connected) {
            _pollTimer?.cancel();
            _pollTimer = null;
            unawaited(_catchUp());
          } else {
            _startPolling();
          }
        }),
      );
    if (myUserId != null) {
      _subscriptions.add(
        _realtime.channel('users.$myUserId').listen((event) {
          if (event.name == 'deal.updated' && event.data['conversation_id'] == conversationId) {
            unawaited(_refreshHeader());
          }
        }),
      );
    }
    if (_realtime.state != RealtimeState.connected) _startPolling();
  }

  void _onEvent(RealtimeEvent event) {
    switch (event.name) {
      case 'message.sent':
        final json = event.data['message'];
        if (json is! Map) return;
        final message = ChatMappers.message(json.cast<String, dynamic>());
        _merge([message]);
        if (!message.isMine(myUserId)) {
          emit(state.copyWith(otherTyping: false));
          unawaited(_chat.markRead(conversationId));
        }
        if (message.type == MessageType.deal || message.type == MessageType.meeting) {
          unawaited(_refreshHeader());
        }
      case 'conversation.read':
        if (event.data['reader_id'] == myUserId) return;
        final at = DateTime.tryParse('${event.data['read_at']}');
        final conversation = state.conversation;
        if (at != null && conversation != null) {
          emit(state.copyWith(conversation: conversation.copyWith(otherReadAt: at)));
        }
      case 'user.typing':
        if (event.data['user_id'] == myUserId) return;
        emit(state.copyWith(otherTyping: true));
        _typingTimer?.cancel();
        _typingTimer = Timer(_typingTimeout, () {
          if (!isClosed) emit(state.copyWith(otherTyping: false));
        });
    }
  }

  /// Adds messages not on screen yet, keeping newest first.
  void _merge(List<ChatMessage> incoming) {
    final known = state.messages.map((m) => m.id).toSet();
    final fresh = incoming.where((m) => known.add(m.id)).toList();
    if (fresh.isEmpty) return;
    final merged = [...fresh, ...state.messages]
      ..sort((a, b) {
        // Unsent local messages stay at the bottom of the conversation (top of the list).
        if (a.sendState != SendState.sent && b.sendState == SendState.sent) return -1;
        if (b.sendState != SendState.sent && a.sendState == SendState.sent) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });
    emit(state.copyWith(messages: merged));
  }

  void _startPolling() {
    _pollTimer ??= Timer.periodic(_pollInterval, (_) => unawaited(_catchUp()));
  }

  Future<void> _catchUp() async {
    final result = await _chat.messages(conversationId, cancelToken: _cancelToken);
    if (isClosed) return;
    if (result case Ok(:final value)) {
      final hadNew = value.items.any((m) => state.messages.every((s) => s.id != m.id));
      _merge(value.items);
      if (hadNew) {
        unawaited(_chat.markRead(conversationId));
        await _refreshHeader();
      }
    }
  }

  Future<void> _refreshHeader() async {
    final result = await _chat.conversation(conversationId);
    if (isClosed) return;
    if (result case Ok(:final value)) emit(state.copyWith(conversation: value));
  }

  @override
  Future<void> close() async {
    _pollTimer?.cancel();
    _typingTimer?.cancel();
    _cancelToken?.cancel();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await super.close();
  }
}
