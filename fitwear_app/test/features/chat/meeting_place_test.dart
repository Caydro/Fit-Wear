import 'dart:async';

import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/core/services/image_picker_service.dart';
import 'package:fit_wear/features/chat/data/services/chat_mappers.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/domain/repositories/chat_repository.dart';
import 'package:fit_wear/features/chat/ui/view_models/chat_view_model.dart';
import 'package:fit_wear/features/chat/ui/views/chat_view.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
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

Map<String, dynamic> placeJson({String id = 'p1', String by = 'other'}) => {
  'id': id,
  'status': 'proposed',
  'proposed_by': by,
  'latitude': 30.0626,
  'longitude': 31,
  'name': 'City Stars, gate 4',
  'address': 'Omar Ibn El-Khattab, Nasr City',
};

Map<String, dynamic> meetingMessage(String id, String event, {String sender = 'other'}) => {
  ...messageJson(id, sender: sender, at: '2026-12-22T10:05:00Z'),
  'type': 'meeting',
  'body': null,
  'meeting': {'event': event, 'place': placeJson()},
};

Conversation conversationWith({Map<String, dynamic>? pinned, Map<String, dynamic>? proposed}) =>
    ChatMappers.conversation({
      ...conversationJson(),
      'meeting': {'pinned': pinned, 'proposed': proposed},
    });

void main() {
  const picked = PickedLocation(point: GeoPoint(30.0626, 31), area: 'City Stars, gate 4');
  late _MockChat chat;
  late _Realtime realtime;

  setUpAll(() => registerFallbackValue(picked));

  setUp(() {
    chat = _MockChat();
    realtime = _Realtime();
    when(() => chat.conversation('c1')).thenAnswer((_) async => Ok(conversationWith()));
    when(
      () => chat.messages(
        'c1',
        before: any(named: 'before'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => Ok(CursorPage(items: [ChatMappers.message(messageJson('m1'))])));
    when(() => chat.markRead('c1')).thenAnswer((_) async => const Ok(null));
  });

  ChatViewModel build() => ChatViewModel(chat, realtime, conversationId: 'c1', myUserId: 'me');

  MeetingUpdate update(String event, {Conversation? conversation}) => MeetingUpdate(
    conversation: conversation ?? conversationWith(),
    message: ChatMappers.message(meetingMessage('m2', event, sender: 'me')),
  );

  test('directions open Google Maps at the place', () {
    expect(
      conversationWith(pinned: placeJson()).pinnedMeeting!.directionsUri.toString(),
      'https://www.google.com/maps/dir/?api=1&destination=30.0626%2C31.0',
    );
  });

  test('ideas map even without a centre or places', () {
    expect(ChatMappers.placeIdeas({'center': null, 'places': <dynamic>[]}), const PlaceIdeas());
    final ideas = ChatMappers.placeIdeas({
      'center': {'latitude': 30, 'longitude': 31.2},
      'places': [
        {'latitude': 30.1, 'longitude': 31.3, 'title': 'City Stars', 'address': null},
      ],
    });
    expect(ideas.center, const GeoPoint(30, 31.2));
    expect(ideas.places.single.label, 'City Stars');
  });

  test('a suggestion arriving over the socket shows its card and refreshes the banner', () async {
    final vm = build();
    await vm.start();
    when(() => chat.conversation('c1'))
        .thenAnswer((_) async => Ok(conversationWith(proposed: placeJson())));

    realtime.chat.add(
      RealtimeEvent(
        channel: 'conversations.c1',
        name: 'message.sent',
        data: {'message': meetingMessage('m2', 'proposed')},
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(vm.state.messages.first.meeting!.event, MeetingEvent.proposed);
    expect(vm.state.conversation!.proposedMeeting!.id, 'p1');
    await vm.close();
  });

  test('two quick taps suggest once, and the card shows once', () async {
    final gate = Completer<Result<MeetingUpdate>>();
    when(() => chat.proposeMeeting('c1', picked, idempotencyKey: any(named: 'idempotencyKey')))
        .thenAnswer((_) => gate.future);
    final vm = build();
    await vm.start();

    final first = vm.proposeMeeting(picked);
    await vm.proposeMeeting(picked);
    expect(vm.state.isMeetingBusy, isTrue);
    gate.complete(Ok(update('proposed', conversation: conversationWith(proposed: placeJson()))));
    await first;

    verify(() => chat.proposeMeeting('c1', picked, idempotencyKey: any(named: 'idempotencyKey')))
        .called(1);
    expect(vm.state.isMeetingBusy, isFalse);
    expect(vm.state.messages.where((m) => m.type == MessageType.meeting), hasLength(1));
    await vm.close();
  });

  test('accepting something already replaced reports it and reloads the truth', () async {
    when(() => chat.conversation('c1'))
        .thenAnswer((_) async => Ok(conversationWith(proposed: placeJson())));
    when(() => chat.acceptMeeting('c1', 'p1')).thenAnswer((_) async => const Err(NetworkFailure()));
    final vm = build();
    await vm.start();
    when(() => chat.conversation('c1'))
        .thenAnswer((_) async => Ok(conversationWith(proposed: placeJson(id: 'p2'))));

    await vm.acceptMeeting(vm.state.conversation!.proposedMeeting!);

    expect(vm.state.effectId, 1);
    expect(vm.state.conversation!.proposedMeeting!.id, 'p2');
    await vm.close();
  });

  Future<ChatViewModel> pumpChat(
    WidgetTester tester, {
    String language = 'en',
    double textScale = 1,
    ValueChanged<MeetingPlace>? onOpen,
  }) async {
    final vm = build();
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
          pickMeetingPlace: (_, _) async => picked,
          onOpenMeetingPlace: (_, place) => onOpen?.call(place),
        ),
      ),
      languageCode: language,
      textScale: textScale,
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    return vm;
  }

  testWidgets('the other member can accept, and the agreed place is pinned', (tester) async {
    when(() => chat.conversation('c1'))
        .thenAnswer((_) async => Ok(conversationWith(proposed: placeJson())));
    when(() => chat.acceptMeeting('c1', 'p1')).thenAnswer(
      (_) async => Ok(update('accepted', conversation: conversationWith(pinned: placeJson()))),
    );
    MeetingPlace? opened;
    final vm = await pumpChat(tester, onOpen: (place) => opened = place);
    expect(find.text('Meet here?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Meeting place agreed'), findsOneWidget);
    expect(find.text('You agreed on the meeting place'), findsOneWidget);
    await tester.tap(find.text('Meeting place agreed'));
    expect(opened?.id, 'p1');
    await tester.runAsync(vm.close);
  });

  testWidgets('your own suggestion can be withdrawn but not accepted', (tester) async {
    when(() => chat.conversation('c1'))
        .thenAnswer((_) async => Ok(conversationWith(proposed: placeJson(by: 'me'))));
    final vm = await pumpChat(tester);

    expect(find.text('Withdraw'), findsOneWidget);
    expect(find.text('Accept'), findsNothing);
    await tester.runAsync(vm.close);
  });

  testWidgets('the map button suggests the picked place', (tester) async {
    when(() => chat.proposeMeeting('c1', picked, idempotencyKey: any(named: 'idempotencyKey')))
        .thenAnswer((_) async => Ok(update('proposed')));
    final vm = await pumpChat(tester);

    await tester.tap(find.byTooltip('Suggest a meeting place'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('You suggested a meeting place'), findsOneWidget);
    await tester.runAsync(vm.close);
  });

  for (final language in ['en', 'ar']) {
    testWidgets('banner and card fit a small phone at large text ($language)', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(360, 720);
      addTearDown(tester.view.reset);
      when(() => chat.conversation('c1')).thenAnswer(
        (_) async => Ok(
          conversationWith(
            pinned: placeJson(),
            proposed: placeJson(id: 'p2'),
          ),
        ),
      );
      when(
        () => chat.messages(
          'c1',
          before: any(named: 'before'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => Ok(CursorPage(items: [ChatMappers.message(meetingMessage('m2', 'proposed'))])),
      );

      final vm = await pumpChat(tester, language: language, textScale: 1.6);

      expect(tester.takeException(), isNull);
      expect(find.text('City Stars, gate 4'), findsWidgets);
      await tester.runAsync(vm.close);
    });
  }
}
