import 'dart:async';

import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/core/services/image_picker_service.dart';
import 'package:fit_wear/features/chat/data/services/chat_mappers.dart';
import 'package:fit_wear/features/chat/domain/repositories/chat_repository.dart';
import 'package:fit_wear/features/chat/ui/view_models/chat_view_model.dart';
import 'package:fit_wear/features/chat/ui/views/chat_view.dart';
import 'package:fit_wear/features/chat/ui/widgets/message_bubble.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/pump_app.dart';
import 'chat_test.dart' show conversationJson, messageJson;

class _MockChat extends Mock implements ChatRepository;

class _MockPicker extends Mock implements ImagePickerService;

class _Realtime implements RealtimeClient {
  final chat = StreamController<RealtimeEvent>.broadcast();

  @override
  RealtimeState get state => RealtimeState.connected;

  @override
  Stream<RealtimeState> get states => const Stream.empty();

  @override
  Stream<RealtimeEvent> channel(String name) =>
      name == 'conversations.c1' ? chat.stream : const Stream.empty();
}

void main() {
  late _MockChat chat;
  late _Realtime realtime;

  // Noon, so a few minutes either way stay on the same day.
  final now = DateTime.now();
  final noon = DateTime(now.year, now.month, now.day, 12);
  String at(int minutes) => noon.add(Duration(minutes: minutes)).toUtc().toIso8601String();

  setUp(() {
    chat = _MockChat();
    realtime = _Realtime();
    when(() => chat.markRead('c1')).thenAnswer((_) async => const Ok(null));
    when(() => chat.typing('c1')).thenAnswer((_) async => const Ok(null));
  });

  /// [messages] newest first, like the API.
  Future<ChatViewModel> pumpChat(
    WidgetTester tester,
    List<Map<String, dynamic>> messages, {
    int unread = 0,
  }) async {
    when(() => chat.conversation('c1')).thenAnswer(
      (_) async => Ok(ChatMappers.conversation({...conversationJson(), 'unread_count': unread})),
    );
    when(
      () => chat.messages(
        'c1',
        before: any(named: 'before'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => Ok(CursorPage(items: messages.map(ChatMappers.message).toList())));
    final vm = ChatViewModel(chat, realtime, conversationId: 'c1', myUserId: 'me');
    unawaited(vm.start());
    await tester.pumpApp(
      BlocProvider.value(
        value: vm,
        child: ChatView(
          myUserId: 'me',
          picker: _MockPicker(),
          onOpenItem: (_, _) {},
          onOpenDeal: (_, _) {},
          onOpenPhoto: (_, _) {},
          pickMeetingPlace: (_, _) async => null,
          onOpenMeetingPlace: (_, _) {},
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    return vm;
  }

  testWidgets('messages sent together join into one block with one time', (tester) async {
    final vm = await pumpChat(tester, [
      messageJson('m3', body: 'third', at: at(30)),
      messageJson('m2', body: 'second', at: at(1)),
      messageJson('m1', body: 'first', at: at(0)),
    ]);

    MessageBubble bubble(String text) =>
        tester.widget(find.ancestor(of: find.text(text), matching: find.byType(MessageBubble)));
    expect(bubble('first').joinsNewer, isTrue);
    expect(bubble('second').joinsOlder, isTrue);
    expect(bubble('second').joinsNewer, isFalse);
    expect(bubble('third').joinsOlder, isFalse);
    expect(find.textContaining('12:00'), findsNothing);
    expect(find.textContaining('12:01'), findsOneWidget);
    await tester.runAsync(vm.close);
  });

  testWidgets('days are named and unread messages start under a line', (tester) async {
    final vm = await pumpChat(tester, [
      messageJson('m4', body: 'newest', at: at(3)),
      messageJson('m3', body: 'oldest unread', at: at(2)),
      messageJson('m2', sender: 'me', body: 'mine', at: at(1)),
      messageJson('m1', body: 'read before', at: at(-24 * 60)),
    ], unread: 2);

    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(vm.state.firstUnreadId, 'm3');
    final line = tester.getCenter(find.text('New messages')).dy;
    expect(line, greaterThan(tester.getCenter(find.text('mine')).dy));
    expect(line, lessThan(tester.getCenter(find.text('oldest unread')).dy));
    await tester.runAsync(vm.close);
  });

  testWidgets('a hidden phone number is explained under its message', (tester) async {
    final vm = await pumpChat(tester, [messageJson('m1', body: 'Call me on •••', at: at(0))]);

    // Once at the start of the chat, once where it matters.
    expect(
      find.textContaining(
        'Phone numbers and links show once a deal is accepted.',
        findRichText: true,
      ),
      findsNWidgets(2),
    );
    await tester.runAsync(vm.close);
  });

  testWidgets('an empty chat offers questions that fill the field without sending', (tester) async {
    final vm = await pumpChat(tester, []);

    await tester.tap(find.text('Is it still available?'));
    await tester.pump();

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Is it still available?',
    );
    verifyNever(() => chat.sendText(any(), any()));
    await tester.runAsync(vm.close);
  });

  testWidgets('sending needs text; the side buttons make room while writing', (tester) async {
    final vm = await pumpChat(tester, [messageJson('m1', at: at(0))]);
    bool canSend() =>
        tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.send_rounded)).onPressed !=
        null;
    expect(find.byTooltip('Send a photo'), findsOneWidget);
    expect(canSend(), isFalse);

    await tester.enterText(find.byType(TextField), 'Hi');
    await tester.pump();

    expect(canSend(), isTrue);
    expect(find.byTooltip('Send a photo'), findsNothing);
    await tester.runAsync(vm.close);
  });

  testWidgets('scrolled up, a button counts new messages and leads back to them', (tester) async {
    final vm = await pumpChat(tester, [
      for (var i = 40; i > 0; i--) messageJson('m$i', body: 'message $i', at: at(i)),
    ]);
    expect(find.byTooltip('Go to the latest message'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pump(const Duration(milliseconds: 300));
    realtime.chat.add(
      RealtimeEvent(
        channel: 'conversations.c1',
        name: 'message.sent',
        data: {'message': messageJson('m41', body: 'just now', at: at(41))},
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.widgetWithText(Badge, '1'), findsOneWidget);

    await tester.tap(find.byTooltip('Go to the latest message'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('just now'), findsOneWidget);
    expect(find.byTooltip('Go to the latest message'), findsNothing);
    await tester.runAsync(vm.close);
  });
}
