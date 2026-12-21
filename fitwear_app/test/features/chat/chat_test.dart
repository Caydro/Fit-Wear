import 'dart:async';
import 'dart:convert';

import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/chat/data/services/chat_mappers.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/domain/repositories/chat_repository.dart';
import 'package:fit_wear/features/chat/ui/view_models/chat_view_model.dart';
import 'package:fit_wear/features/chat/ui/view_models/inbox_view_models.dart';
import 'package:fit_wear/features/onboarding/domain/models/app_config.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/app_config_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../helpers/fakes.dart';

class _MockChat extends Mock implements ChatRepository;

class _MockNotifications extends Mock implements NotificationsRepository;

class _MockAuth extends Mock implements AuthRepository;

class _MockConfig extends Mock implements AppConfigRepository;

class _MockAuthorizer extends Mock implements RealtimeAuthorizer;

class _FakeRealtime implements RealtimeClient {
  final controllers = <String, StreamController<RealtimeEvent>>{};
  final stateController = StreamController<RealtimeState>.broadcast();
  RealtimeState current = RealtimeState.connected;

  @override
  RealtimeState get state => current;

  @override
  Stream<RealtimeState> get states => stateController.stream;

  @override
  Stream<RealtimeEvent> channel(String name) =>
      (controllers[name] ??= StreamController<RealtimeEvent>.broadcast()).stream;

  void push(String channel, String name, Map<String, dynamic> data) =>
      controllers[channel]?.add(RealtimeEvent(channel: channel, name: name, data: data));
}

class _MockSocket extends Mock implements WebSocketChannel;

class _MockSink extends Mock implements WebSocketSink;

/// A socket whose server side the test drives.
class _FakeSocket {
  _FakeSocket() {
    when(() => channel.stream).thenAnswer((_) => fromServer.stream);
    when(() => channel.sink).thenReturn(sink);
    when(() => sink.add(any<dynamic>())).thenAnswer((invocation) {
      toServer.add(
        jsonDecode(invocation.positionalArguments.first as String) as Map<String, dynamic>,
      );
    });
    when(() => sink.close(any(), any())).thenAnswer((_) async {});
    when(sink.close).thenAnswer((_) async {});
  }

  final channel = _MockSocket();
  final sink = _MockSink();
  final fromServer = StreamController<dynamic>();
  final toServer = <Map<String, dynamic>>[];

  void serverSends(Map<String, dynamic> frame) => fromServer.add(jsonEncode(frame));
}

class _Connector implements WebSocketConnector {
  _Connector(this.socket);

  final _FakeSocket socket;
  Uri? lastUri;

  @override
  WebSocketChannel connect(Uri uri) {
    lastUri = uri;
    return socket.channel;
  }
}

Map<String, dynamic> messageJson(
  String id, {
  String sender = 'other',
  String body = 'hi',
  String at = '2026-12-22T10:00:00Z',
}) => {
  'id': id,
  'conversation_id': 'c1',
  'type': 'text',
  'sender_id': sender,
  'body': body,
  'created_at': at,
};

Map<String, dynamic> conversationJson({bool blocked = false}) => {
  'id': 'c1',
  'my_role': 'buyer',
  'item': {'id': 'i1', 'status': 'active', 'title': 'Denim jacket'},
  'other_party': {'id': 'other', 'name': 'Nour'},
  'unread_count': 0,
  'contact_unlocked': false,
  'is_blocked': blocked,
  'open_deal': {'id': 'd1', 'status': 'pending', 'kind': 'offer'},
};

AppConfig config({RealtimeConfig? realtime}) => AppConfig(
  currencyCode: 'EGP',
  currencyMinorUnit: 2,
  minimumVersions: const {},
  latestVersions: const {},
  storeUrls: const {},
  maintenance: false,
  featureFlags: const {},
  fees: const {},
  maxPhotos: 10,
  titleMinLength: 3,
  titleMaxLength: 80,
  descriptionMaxLength: 1000,
  pageSize: 20,
  distanceOptionsKm: const [],
  realtime: realtime,
);

void main() {
  test('maps messages, deal cards and conversations', () {
    final card = ChatMappers.message({
      'id': 'm1',
      'conversation_id': 'c1',
      'type': 'deal',
      'sender_id': 'me',
      'deal': {
        'id': 'd1',
        'event': 'countered',
        'kind': 'offer',
        'amount_minor': 45000,
        'currency': 'EGP',
        'offered_count': 0,
      },
      'created_at': '2026-12-22T10:00:00Z',
    });
    expect(card.deal!.amount!.amountMinor, 45000);
    expect(card.deal!.event, 'countered');

    final conversation = ChatMappers.conversation(conversationJson());
    expect(conversation.openDeal!.id, 'd1');
    expect(conversation.otherParty.name, 'Nour');
  });

  group('ChatViewModel', () {
    late _MockChat chat;
    late _FakeRealtime realtime;

    setUp(() {
      chat = _MockChat();
      realtime = _FakeRealtime();
      when(() => chat.conversation('c1'))
          .thenAnswer((_) async => Ok(ChatMappers.conversation(conversationJson())));
      when(
        () => chat.messages(
          'c1',
          before: any(named: 'before'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => Ok(CursorPage(items: [ChatMappers.message(messageJson('m1'))])));
      when(() => chat.markRead('c1')).thenAnswer((_) async => const Ok(null));
      when(() => chat.typing('c1')).thenAnswer((_) async => const Ok(null));
    });

    ChatViewModel build() => ChatViewModel(chat, realtime, conversationId: 'c1', myUserId: 'me');

    test('loads, marks read, and adds live messages once', () async {
      final vm = build();
      await vm.start();
      expect(vm.state.messages.single.id, 'm1');
      verify(() => chat.markRead('c1')).called(1);

      final live = {'message': messageJson('m2', at: '2026-12-22T10:05:00Z')};
      realtime
        ..push('conversations.c1', 'message.sent', live)
        ..push('conversations.c1', 'message.sent', live);
      await Future<void>.delayed(Duration.zero);

      expect(vm.state.messages.map((m) => m.id), ['m2', 'm1']);
      await vm.close();
    });

    test('a sent message shows at once and is replaced by the server copy', () async {
      final gate = Completer<Result<ChatMessage>>();
      when(() => chat.sendText('c1', 'hello')).thenAnswer((_) => gate.future);
      final vm = build();
      await vm.start();

      unawaited(vm.sendText('  hello '));
      await Future<void>.delayed(Duration.zero);
      expect(vm.state.messages.first.sendState, SendState.sending);

      gate.complete(Ok(ChatMappers.message(messageJson('m9', sender: 'me', body: 'hello'))));
      await Future<void>.delayed(Duration.zero);
      expect(vm.state.messages.first.id, 'm9');
      expect(vm.state.messages.where((m) => m.body == 'hello'), hasLength(1));
      await vm.close();
    });

    test('a failed message can be retried', () async {
      var attempts = 0;
      when(() => chat.sendText('c1', 'hello')).thenAnswer((_) async {
        attempts++;
        return attempts == 1
            ? const Err(NetworkFailure())
            : Ok(ChatMappers.message(messageJson('m9', sender: 'me', body: 'hello')));
      });
      final vm = build();
      await vm.start();

      await vm.sendText('hello');
      final failed = vm.state.messages.first;
      expect(failed.sendState, SendState.failed);
      expect(vm.state.actionFailure, isA<NetworkFailure>());

      await vm.resend(failed);
      expect(vm.state.messages.first.id, 'm9');
      await vm.close();
    });

    test('typing shows briefly and read receipts update', () async {
      final vm = ChatViewModel(
        chat,
        realtime,
        conversationId: 'c1',
        myUserId: 'me',
        typingTimeout: const Duration(milliseconds: 20),
      );
      await vm.start();

      realtime.push('conversations.c1', 'user.typing', {'user_id': 'other'});
      await Future<void>.delayed(Duration.zero);
      expect(vm.state.otherTyping, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(vm.state.otherTyping, isFalse);

      realtime.push('conversations.c1', 'conversation.read', {
        'reader_id': 'other',
        'read_at': '2026-12-22T11:00:00Z',
      });
      await Future<void>.delayed(Duration.zero);
      expect(vm.state.conversation!.otherReadAt, DateTime.parse('2026-12-22T11:00:00Z'));
      await vm.close();
    });

    test('typing pings are throttled', () async {
      final vm = build();
      await vm.start();
      vm
        ..typing()
        ..typing()
        ..typing();
      verify(() => chat.typing('c1')).called(1);
      await vm.close();
    });

    test('without a live connection it checks for new messages itself', () async {
      realtime.current = RealtimeState.disconnected;
      final vm = ChatViewModel(
        chat,
        realtime,
        conversationId: 'c1',
        myUserId: 'me',
        pollInterval: const Duration(milliseconds: 20),
      );
      await vm.start();
      when(
        () => chat.messages(
          'c1',
          before: any(named: 'before'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => Ok(
          CursorPage(
            items: [
              ChatMappers.message(messageJson('m3', at: '2026-12-22T10:10:00Z')),
              ChatMappers.message(messageJson('m1')),
            ],
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(vm.state.messages.first.id, 'm3');
      await vm.close();
    });

    test('blocked chats refuse to send', () async {
      when(() => chat.conversation('c1'))
          .thenAnswer((_) async => Ok(ChatMappers.conversation(conversationJson(blocked: true))));
      final vm = build();
      await vm.start();
      await vm.sendText('hello');
      verifyNever(() => chat.sendText(any(), any()));
      await vm.close();
    });
  });

  group('PusherRealtimeClient', () {
    test('connects on first listener, signs the private channel and delivers events', () async {
      final socket = _FakeSocket();
      final connector = _Connector(socket);
      final configRepo = _MockConfig();
      final authorizer = _MockAuthorizer();
      final auth = _MockAuth();
      final users = StreamController<AppUser?>.broadcast();
      when(() => auth.userChanges).thenAnswer((_) => users.stream);
      when(() => configRepo.current).thenReturn(
        config(
          realtime: const RealtimeConfig(
            key: 'app-key',
            host: 'rt.example.com',
            port: 443,
            secure: true,
          ),
        ),
      );
      when(() => authorizer.authorize('123.456', 'private-conversations.c1'))
          .thenAnswer((_) async => 'app-key:sig');
      final client = PusherRealtimeClient(configRepo, authorizer, connector, auth);

      final events = <RealtimeEvent>[];
      final subscription = client.channel('conversations.c1').listen(events.add);
      expect(connector.lastUri.toString(), startsWith('wss://rt.example.com:443/app/app-key'));

      socket.serverSends({
        'event': 'pusher:connection_established',
        'data': jsonEncode({'socket_id': '123.456', 'activity_timeout': 30}),
      });
      await Future<void>.delayed(Duration.zero);
      expect(client.state, RealtimeState.connected);
      expect(socket.toServer.last, {
        'event': 'pusher:subscribe',
        'data': {'channel': 'private-conversations.c1', 'auth': 'app-key:sig'},
      });

      socket
        ..serverSends({'event': 'pusher:ping', 'data': '{}'})
        ..serverSends({
          'event': 'message.sent',
          'channel': 'private-conversations.c1',
          'data': jsonEncode({'conversation_id': 'c1'}),
        });
      await Future<void>.delayed(Duration.zero);
      expect(socket.toServer.any((f) => f['event'] == 'pusher:pong'), isTrue);
      expect(
        events.single,
        const RealtimeEvent(
          channel: 'conversations.c1',
          name: 'message.sent',
          data: {'conversation_id': 'c1'},
        ),
      );

      await subscription.cancel();
      expect(client.state, RealtimeState.disconnected);
      await client.dispose();
      await users.close();
    });

    test('without realtime config it stays quiet instead of failing', () async {
      final configRepo = _MockConfig();
      final auth = _MockAuth();
      when(() => auth.userChanges).thenAnswer((_) => const Stream.empty());
      when(() => configRepo.current).thenReturn(config());
      final connector = _Connector(_FakeSocket());
      final client = PusherRealtimeClient(configRepo, _MockAuthorizer(), connector, auth);

      final subscription = client.channel('users.me').listen((_) {});
      expect(connector.lastUri, isNull);
      expect(client.state, RealtimeState.disconnected);
      await subscription.cancel();
      await client.dispose();
    });
  });

  group('BadgesViewModel', () {
    test('follows the session: counts for members, zero after sign-out', () async {
      final chat = _MockChat();
      final notifications = _MockNotifications();
      final auth = _MockAuth();
      final users = StreamController<AppUser?>.broadcast();
      when(() => auth.userChanges).thenAnswer((_) => users.stream);
      when(() => auth.currentUser).thenReturn(testUser());
      when(chat.unreadCount).thenAnswer((_) async => const Ok(3));
      when(notifications.unreadCount).thenAnswer((_) async => const Ok(2));
      final realtime = _FakeRealtime();

      final badges = BadgesViewModel(chat, notifications, realtime, auth);
      await Future<void>.delayed(Duration.zero);
      expect(badges.state, const BadgesState(unreadMessages: 3, unreadNotifications: 2));

      users.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(badges.state, const BadgesState());
      await badges.close();
      await users.close();
    });
  });
}
