import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/network/api_client.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/app_config_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Whether the live connection (WebSocket) is up.
enum RealtimeState { disconnected, connecting, connected }

/// One event pushed by the server on a channel.
class RealtimeEvent extends Equatable {
  const RealtimeEvent({required this.channel, required this.name, required this.data});

  final String channel;
  final String name;
  final Map<String, dynamic> data;

  @override
  List<Object?> get props => [channel, name, data];
}

/// Live updates for chats and deals. Screens subscribe to private channels by name
/// (for example `conversations.<id>`); with no connection they simply get no events
/// and refresh on their own instead.
abstract interface class RealtimeClient {
  RealtimeState get state;
  Stream<RealtimeState> get states;

  /// Events on the private channel [name]. Listening subscribes; cancelling the last
  /// listener unsubscribes, and the socket closes when nothing listens.
  Stream<RealtimeEvent> channel(String name);
}

/// Opens WebSocket connections. Separate so tests can provide a fake socket.
@lazySingleton
class WebSocketConnector {
  WebSocketChannel connect(Uri uri) => WebSocketChannel.connect(uri);
}

/// Signs private channel subscriptions through the API (POST /broadcasting/auth).
@lazySingleton
class RealtimeAuthorizer {
  RealtimeAuthorizer(this._api);

  final ApiClient _api;

  Future<String> authorize(String socketId, String channel) async {
    final body = await _api.postRaw(
      '/broadcasting/auth',
      data: {'socket_id': socketId, 'channel_name': channel},
    );
    final auth = body['auth'];
    if (auth is! String) throw const FormatException('Missing channel signature');
    return auth;
  }
}

/// Pusher protocol 7 client for Laravel Reverb.
@LazySingleton(as: RealtimeClient)
class PusherRealtimeClient implements RealtimeClient {
  PusherRealtimeClient(this._config, this._authorizer, this._connector, AuthRepository auth) {
    // Never keep a socket authorised for a member who signed out.
    _authSubscription = auth.userChanges.listen((user) {
      if (user == null) unawaited(_close());
    });
  }

  static const _maxBackoff = Duration(seconds: 30);
  static const _privatePrefix = 'private-';

  final AppConfigRepository _config;
  final RealtimeAuthorizer _authorizer;
  final WebSocketConnector _connector;
  late final StreamSubscription<AppUser?> _authSubscription;

  final _channels = <String, StreamController<RealtimeEvent>>{};
  final _stateController = StreamController<RealtimeState>.broadcast();
  RealtimeState _state = RealtimeState.disconnected;
  WebSocketChannel? _socket;
  StreamSubscription<Object?>? _socketSubscription;
  String? _socketId;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  Duration _activityTimeout = const Duration(seconds: 30);
  int _attempt = 0;
  bool _closing = false;

  @override
  RealtimeState get state => _state;

  @override
  Stream<RealtimeState> get states => _stateController.stream;

  @override
  Stream<RealtimeEvent> channel(String name) {
    final full = '$_privatePrefix$name';
    final existing = _channels[full];
    if (existing != null) return existing.stream;

    late final StreamController<RealtimeEvent> controller;
    controller = StreamController<RealtimeEvent>.broadcast(
      onListen: () {
        if (_state == RealtimeState.connected) {
          unawaited(_subscribe(full));
        } else {
          _ensureConnected();
        }
      },
      onCancel: () {
        _channels.remove(full);
        unawaited(controller.close());
        _send({
          'event': 'pusher:unsubscribe',
          'data': {'channel': full},
        });
        if (_channels.isEmpty) unawaited(_close());
      },
    );
    _channels[full] = controller;
    return controller.stream;
  }

  void _ensureConnected() {
    if (_state != RealtimeState.disconnected || _reconnectTimer != null) return;
    final config = _config.current?.realtime;
    if (config == null) return;
    _closing = false;
    _setState(RealtimeState.connecting);
    try {
      final socket = _socket = _connector.connect(config.socketUri);
      _socketSubscription = socket.stream.listen(
        _onFrame,
        onError: (Object _) => _onDropped(),
        onDone: _onDropped,
        cancelOnError: true,
      );
    } on Object {
      _onDropped();
    }
  }

  void _onFrame(Object? frame) {
    if (frame is! String) return;
    final Map<String, dynamic> message;
    try {
      message = jsonDecode(frame) as Map<String, dynamic>;
    } on Object {
      return;
    }
    _schedulePing();
    final event = message['event'] as String?;
    final data = _decodeData(message['data']);
    switch (event) {
      case 'pusher:connection_established':
        _socketId = data['socket_id'] as String?;
        final timeout = (data['activity_timeout'] as num?)?.toInt();
        if (timeout != null && timeout > 0) _activityTimeout = Duration(seconds: timeout);
        _attempt = 0;
        _setState(RealtimeState.connected);
        for (final channel in _channels.keys.toList()) {
          unawaited(_subscribe(channel));
        }
      case 'pusher:ping':
        _send({'event': 'pusher:pong', 'data': <String, dynamic>{}});
      case 'pusher:error':
        final code = (data['code'] as num?)?.toInt() ?? 0;
        // 4000-4099: do not reconnect (bad app key, over quota). Others are temporary.
        if (code >= 4000 && code < 4100) _closing = true;
      default:
        final channel = message['channel'] as String?;
        if (event == null || channel == null || event.startsWith('pusher')) return;
        _channels[channel]?.add(
          RealtimeEvent(channel: channel.substring(_privatePrefix.length), name: event, data: data),
        );
    }
  }

  Future<void> _subscribe(String channel) async {
    final socketId = _socketId;
    if (socketId == null) return;
    try {
      final auth = await _authorizer.authorize(socketId, channel);
      if (_socketId != socketId || !_channels.containsKey(channel)) return;
      _send({
        'event': 'pusher:subscribe',
        'data': {'channel': channel, 'auth': auth},
      });
    } on Object catch (error) {
      // Refused or offline: this channel stays silent and the screen keeps refreshing itself.
      debugPrint('Realtime: could not subscribe ($error)');
    }
  }

  void _onDropped() {
    _pingTimer?.cancel();
    unawaited(_socketSubscription?.cancel());
    _socketSubscription = null;
    _socket = null;
    _socketId = null;
    _setState(RealtimeState.disconnected);
    if (_closing || _channels.isEmpty) return;
    final seconds = min(_maxBackoff.inSeconds, pow(2, _attempt).toInt());
    _attempt++;
    _reconnectTimer = Timer(Duration(seconds: seconds), () {
      _reconnectTimer = null;
      _ensureConnected();
    });
  }

  void _schedulePing() {
    _pingTimer?.cancel();
    _pingTimer = Timer(
      _activityTimeout,
      () => _send({'event': 'pusher:ping', 'data': <String, dynamic>{}}),
    );
  }

  void _send(Map<String, dynamic> message) {
    if (_state != RealtimeState.connected) return;
    _socket?.sink.add(jsonEncode(message));
  }

  Future<void> _close() async {
    _closing = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _pingTimer?.cancel();
    _setState(RealtimeState.disconnected);
    final socket = _socket;
    _socket = null;
    _socketId = null;
    await _socketSubscription?.cancel();
    _socketSubscription = null;
    await socket?.sink.close();
    _setState(RealtimeState.disconnected);
  }

  void _setState(RealtimeState state) {
    if (_state == state) return;
    _state = state;
    _stateController.add(state);
  }

  /// Pusher sends `data` as a JSON string inside the JSON frame.
  static Map<String, dynamic> _decodeData(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is String && data.isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) return decoded;
      } on Object {
        return const {};
      }
    }
    return const {};
  }

  /// For tests and app shutdown.
  Future<void> dispose() async {
    await _authSubscription.cancel();
    await _close();
    await _stateController.close();
  }
}
