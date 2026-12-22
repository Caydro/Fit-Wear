import 'dart:async';

import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/core/services/image_picker_service.dart';
import 'package:fit_wear/features/chat/data/services/chat_mappers.dart';
import 'package:fit_wear/features/chat/domain/repositories/chat_repository.dart';
import 'package:fit_wear/features/chat/ui/view_models/chat_view_model.dart';
import 'package:fit_wear/features/chat/ui/views/chat_view.dart';
import 'package:fit_wear/features/deals/data/services/deal_mappers.dart';
import 'package:fit_wear/features/deals/domain/repositories/deals_repository.dart';
import 'package:fit_wear/features/deals/ui/view_models/deal_details_view_model.dart';
import 'package:fit_wear/features/deals/ui/views/deal_details_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/pump_app.dart';
import '../chat/chat_test.dart' show conversationJson, messageJson;
import 'deals_test.dart' show dealJson;

class _MockDeals extends Mock implements DealsRepository;

class _MockChat extends Mock implements ChatRepository;

class _MockPicker extends Mock implements ImagePickerService;

class _QuietRealtime implements RealtimeClient {
  @override
  RealtimeState get state => RealtimeState.connected;

  @override
  Stream<RealtimeState> get states => const Stream.empty();

  @override
  Stream<RealtimeEvent> channel(String name) => const Stream.empty();
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('a seller whose turn it is sees Accept first, then decline and counter', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    final deals = _MockDeals();
    when(() => deals.get('d1')).thenAnswer((_) async => Ok(DealMappers.deal(dealJson())));
    final viewModel = DealDetailsViewModel(deals, _QuietRealtime(), 'd1');
    unawaited(viewModel.load());

    await tester.pumpApp(
      BlocProvider.value(
        value: viewModel,
        child: DealDetailsView(
          paymentsEnabled: false,
          onOpenItem: (_, _) {},
          onOpenChat: (_, _) {},
          onCounter: (_, _) async => false,
          shouldShowSafetyTips: () async => false,
          onOpenCheckout: (_, _) async {},
        ),
      ),
    );
    await _settle(tester);

    expect(find.text('Your turn to answer'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Accept'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Decline'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Counter'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('top-up from the buyer'),
      200,
      // The page list, not the horizontal item strips inside it.
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('top-up from the buyer'), findsOneWidget);
    await tester.runAsync(viewModel.close);
  });

  testWidgets('chat shows bubbles, the open deal banner and the contact notice', (tester) async {
    final chat = _MockChat();
    when(() => chat.conversation('c1'))
        .thenAnswer((_) async => Ok(ChatMappers.conversation(conversationJson())));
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
            ChatMappers.message(messageJson('m2', sender: 'me', body: 'Still available?')),
            ChatMappers.message(messageJson('m1', body: 'Hello!')),
          ],
        ),
      ),
    );
    when(() => chat.markRead('c1')).thenAnswer((_) async => const Ok(null));
    final viewModel = ChatViewModel(chat, _QuietRealtime(), conversationId: 'c1', myUserId: 'me');
    unawaited(viewModel.start());

    await tester.pumpApp(
      BlocProvider.value(
        value: viewModel,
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
    await _settle(tester);

    expect(find.text('Hello!'), findsOneWidget);
    expect(find.text('Still available?'), findsOneWidget);
    expect(find.text('View deal'), findsOneWidget);
    expect(
      find.textContaining('Phone numbers and links show once a deal is accepted.'),
      findsOneWidget,
    );
    await tester.runAsync(viewModel.close);
  });
}
