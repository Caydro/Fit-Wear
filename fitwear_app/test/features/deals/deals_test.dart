import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/features/deals/data/services/deal_mappers.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/deals/domain/repositories/deals_repository.dart';
import 'package:fit_wear/features/deals/ui/view_models/deal_composer_view_model.dart';
import 'package:fit_wear/features/deals/ui/view_models/deal_details_view_model.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/domain/repositories/listing_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDeals extends Mock implements DealsRepository;

class _MockListings extends Mock implements ListingRepository;

class _FakeRealtime implements RealtimeClient {
  final controllers = <String, StreamController<RealtimeEvent>>{};

  @override
  RealtimeState get state => RealtimeState.connected;

  @override
  Stream<RealtimeState> get states => const Stream.empty();

  @override
  Stream<RealtimeEvent> channel(String name) =>
      (controllers[name] ??= StreamController<RealtimeEvent>.broadcast()).stream;

  void push(String channel, String name, Map<String, dynamic> data) =>
      controllers[channel]?.add(RealtimeEvent(channel: channel, name: name, data: data));
}

Map<String, dynamic> dealJson({
  String status = 'pending',
  List<String> actions = const ['accept', 'decline', 'counter'],
  String kind = 'offer',
}) => {
  'id': 'd1',
  'conversation_id': 'c1',
  'kind': kind,
  'status': status,
  'my_role': 'seller',
  'is_my_turn': true,
  'actions': actions,
  'item': {
    'id': 'i1',
    'status': 'active',
    'title': 'Denim jacket',
    'price': {'amount_minor': 50000, 'currency': 'EGP'},
  },
  'item_delivery': {
    'meetup': true,
    'shipping': true,
    'allow_cash_meetup': true,
    'shipping_paid_by': 'buyer',
  },
  'offered_items': [
    {'id': 'i2', 'status': 'active', 'title': 'Hoodie'},
  ],
  'amount': {'amount_minor': 40000, 'currency': 'EGP'},
  'top_up': {'amount_minor': 5000, 'currency': 'EGP', 'payer': 'buyer'},
  'other_party': {
    'id': 'u2',
    'name': 'Nour',
    'rating_avg': 4.5,
    'rating_count': 3,
    'completed_deals_count': 2,
  },
  'payment_method': 'in_app',
  'events': [
    {'type': 'opened', 'by_me': false, 'at': '2026-12-22T10:00:00Z', 'data': null},
  ],
};

void main() {
  setUpAll(() {
    registerFallbackValue(const DealTerms(kind: DealKind.offer));
    registerFallbackValue(MyItemsTab.active);
    registerFallbackValue(DeliveryMethod.meetup);
  });

  test('maps the API deal, including actions, top-up and enums with underscores', () {
    final deal = DealMappers.deal(
      dealJson(actions: ['accept', 'mark_shipped', 'confirm_received', 'mystery']),
    );

    expect(deal.actions, {DealAction.accept, DealAction.markShipped, DealAction.confirmReceived});
    expect(deal.topUpPayer, DealParty.buyer);
    expect(deal.paymentMethod, PaymentMethod.inApp);
    expect(deal.delivery.shippingPaidBy, ShippingPayer.buyer);
    expect(deal.offeredItems.single.title, 'Hoodie');
    expect(deal.needsPayment, isTrue);
    expect(deal.events.single.type, 'opened');
  });

  test('terms are sent with API names and without empty fields', () {
    const terms = DealTerms(
      kind: DealKind.exchange,
      offeredItemIds: ['a', 'b'],
      topUpMinor: 5000,
      topUpPayer: DealParty.seller,
      message: '  hi  ',
    );
    expect(terms.toApi(), {
      'kind': 'exchange',
      'offered_item_ids': ['a', 'b'],
      'top_up_minor': 5000,
      'top_up_payer': 'seller',
      'message': 'hi',
    });
    expect(const DealTerms(kind: DealKind.purchase, message: ' ').toApi(), {'kind': 'purchase'});
  });

  group('DealDetailsViewModel', () {
    late _MockDeals deals;
    late _FakeRealtime realtime;

    setUp(() {
      deals = _MockDeals();
      realtime = _FakeRealtime();
      when(() => deals.get('d1')).thenAnswer((_) async => Ok(DealMappers.deal(dealJson())));
    });

    blocTest<DealDetailsViewModel, DealDetailsState>(
      'accepting shows the new state and a confirmation; a second tap is ignored',
      setUp: () => when(() => deals.accept('d1')).thenAnswer(
        (_) async =>
            Ok(DealMappers.deal(dealJson(status: 'accepted', actions: ['arrange', 'cancel']))),
      ),
      build: () => DealDetailsViewModel(deals, realtime, 'd1'),
      act: (vm) async {
        await vm.load();
        await Future.wait([vm.accept(), vm.accept()]);
      },
      verify: (vm) {
        expect(vm.state.deal!.status, DealStatus.accepted);
        expect(vm.state.done, DealActionDone.accepted);
        expect(vm.state.busy, isNull);
        verify(() => deals.accept('d1')).called(1);
      },
    );

    blocTest<DealDetailsViewModel, DealDetailsState>(
      'a refused action reports why and reloads the real state',
      setUp: () =>
          when(() => deals.decline('d1'))
              .thenAnswer((_) async => const Err(ConflictFailure(message: 'Not your turn'))),
      build: () => DealDetailsViewModel(deals, realtime, 'd1'),
      act: (vm) async {
        await vm.load();
        await vm.decline();
      },
      verify: (vm) {
        expect(vm.state.actionFailure, isA<ConflictFailure>());
        verify(() => deals.get('d1')).called(2);
      },
    );

    test('reloads when the other member changes the deal', () async {
      final vm = DealDetailsViewModel(deals, realtime, 'd1', myUserId: 'me');
      await vm.load();
      realtime
        ..push('users.me', 'deal.updated', {'deal_id': 'd1'})
        ..push('users.me', 'deal.updated', {'deal_id': 'other'});
      await Future<void>.delayed(Duration.zero);
      verify(() => deals.get('d1')).called(2);
      await vm.close();
    });
  });

  group('DealComposerViewModel', () {
    late _MockDeals deals;
    late _MockListings listings;

    setUp(() {
      deals = _MockDeals();
      listings = _MockListings();
      when(() => listings.item('i1')).thenAnswer(
        (_) async => const Ok(
          ItemDetails(
            id: 'i1',
            status: ItemStatus.active,
            isOwner: false,
            title: 'Denim jacket',
            dealType: DealType.exchangeOrSell,
            price: Money(50000, 'EGP'),
            photos: [],
            seller: SellerSummary(
              id: 'u2',
              isPhoneVerified: true,
              isIdVerified: false,
              ratingAvg: 0,
              ratingCount: 0,
              completedDeals: 0,
            ),
            negotiable: true,
            allowCashMeetup: true,
            deliveryMeetup: true,
            deliveryShipping: false,
          ),
        ),
      );
      when(() => listings.myItems(MyItemsTab.active, null)).thenAnswer(
        (_) async => const Ok(
          CursorPage(
            items: [
              ItemCard(id: 'm1', status: ItemStatus.active),
              ItemCard(id: 'm2', status: ItemStatus.active),
            ],
          ),
        ),
      );
    });

    test('an offer above the price is not sent', () async {
      final vm = DealComposerViewModel(deals, listings, itemId: 'i1', kind: DealKind.offer);
      await vm.load();
      vm.setAmount(60000);
      await vm.submit();

      expect(vm.state.showProblems, isTrue);
      expect(vm.state.problems, {ComposerProblem.amountTooHigh});
      verifyNever(() => deals.open(any(), any(), idempotencyKey: any(named: 'idempotencyKey')));
      await vm.close();
    });

    test(
      'an exchange needs items and a payer for the top-up, then reuses one idempotency key',
      () async {
        final keys = <String>[];
        var calls = 0;
        when(() => deals.open('i1', any(), idempotencyKey: any(named: 'idempotencyKey')))
            .thenAnswer((invocation) async {
              keys.add(invocation.namedArguments[#idempotencyKey] as String);
              calls++;
              return calls == 1
                  ? const Err(NetworkFailure())
                  : Ok(DealMappers.deal(dealJson(kind: 'exchange')));
            });
        final vm = DealComposerViewModel(deals, listings, itemId: 'i1', kind: DealKind.exchange);
        await vm.load();
        expect(vm.state.myItems, hasLength(2));

        await vm.submit();
        expect(vm.state.problems, contains(ComposerProblem.itemsMissing));

        vm
          ..toggleItem('m1')
          ..setTopUp(5000);
        await vm.submit();
        expect(vm.state.problems, {ComposerProblem.payerMissing});

        vm.setTopUpPayer(DealParty.buyer);
        await vm.submit();
        expect(vm.state.submitFailure, isA<NetworkFailure>());
        await vm.submit();

        expect(vm.state.result, isNotNull);
        expect(keys, hasLength(2));
        expect(keys.toSet(), hasLength(1));
        final sent =
            verify(
                  () =>
                      deals.open('i1', captureAny(), idempotencyKey: any(named: 'idempotencyKey')),
                ).captured.last
                as DealTerms;
        expect(sent.offeredItemIds, ['m1']);
        expect(sent.topUpPayer, DealParty.buyer);
        await vm.close();
      },
    );

    test('countering starts from the current terms and sends a counter', () async {
      final current = DealMappers.deal(dealJson());
      when(() => deals.counter('d1', any())).thenAnswer((_) async => Ok(current));
      final vm = DealComposerViewModel(
        deals,
        listings,
        itemId: 'i1',
        kind: DealKind.offer,
        counterOf: current,
      );
      await vm.load();
      expect(vm.state.amountMinor, 40000);

      vm.setAmount(45000);
      await vm.submit();
      final terms = verify(() => deals.counter('d1', captureAny())).captured.single as DealTerms;
      expect(terms.amountMinor, 45000);
      await vm.close();
    });
  });
}
