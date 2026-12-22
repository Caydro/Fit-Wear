import 'package:bloc_test/bloc_test.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/core/utils/money_format.dart';
import 'package:fit_wear/features/deals/data/services/deal_mappers.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/deals/domain/repositories/deals_repository.dart';
import 'package:fit_wear/features/deals/ui/view_models/deal_details_view_model.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/wallet/data/wallet_repository.dart';
import 'package:fit_wear/features/wallet/domain/wallet_models.dart';
import 'package:fit_wear/features/wallet/ui/wallet_view_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'deals/deals_test.dart' show dealJson;

class _MockWallet extends Mock implements WalletRepository;

class _MockDeals extends Mock implements DealsRepository;

class _QuietRealtime implements RealtimeClient {
  @override
  RealtimeState get state => RealtimeState.connected;

  @override
  Stream<RealtimeState> get states => const Stream.empty();

  @override
  Stream<RealtimeEvent> channel(String name) => const Stream.empty();
}

const _summary = WalletSummary(
  available: Money(100000, 'EGP'),
  pending: Money(0, 'EGP'),
  payoutMinimum: Money(10000, 'EGP'),
  payoutFee: Money(500, 'EGP'),
);

void main() {
  setUpAll(() {
    registerFallbackValue(
      const PayoutRequest(amountMinor: 1, method: PayoutMethod.bankAccount, accountName: 'x'),
    );
    registerFallbackValue(DisputeReason.other);
  });

  test('money input round-trips through the formatter and parser', () {
    for (final minor in [0, 45000, 45050, 7]) {
      expect(parseMoneyInput(formatMoneyInput(minor)), minor);
    }
    expect(formatMoneyInput(45050), '450.50');
    expect(parseMoneyInput('٤٥٠٫٥'), 45050);
  });

  test('maps the payment and dispute parts of a deal', () {
    final deal = DealMappers.deal({
      ...dealJson(status: 'disputed', actions: ['withdraw_dispute']),
      'payment': {
        'status': 'paid',
        'payer_is_me': true,
        'item': {'amount_minor': 50000, 'currency': 'EGP'},
        'top_up': {'amount_minor': 0, 'currency': 'EGP'},
        'protection_fee': {'amount_minor': 3420, 'currency': 'EGP'},
        'total': {'amount_minor': 53420, 'currency': 'EGP'},
        'refunded': {'amount_minor': 0, 'currency': 'EGP'},
      },
      'dispute': {'status': 'open', 'reason': 'not_as_described', 'opened_by_me': true},
    });

    expect(deal.status, DealStatus.disputed);
    expect(deal.actions, {DealAction.withdrawDispute});
    expect(deal.payment!.status, PaymentStatus.paid);
    expect(deal.payment!.topUp, isNull);
    expect(deal.payment!.protectionFee!.amountMinor, 3420);
    expect(deal.dispute!.reason, DisputeReason.notAsDescribed);
  });

  group('DealDetailsViewModel payments', () {
    late _MockDeals deals;

    setUp(() {
      deals = _MockDeals();
      when(() => deals.get('d1')).thenAnswer(
        (_) async =>
            Ok(DealMappers.deal(dealJson(status: 'awaiting_payment', actions: ['pay', 'cancel']))),
      );
    });

    blocTest<DealDetailsViewModel, DealDetailsState>(
      'paying hands the checkout link to the View once',
      setUp: () => when(() => deals.pay('d1')).thenAnswer(
        (_) async => Ok(
          CheckoutLink(
            url: Uri.parse('https://accept.paymob.com/unifiedcheckout/?publicKey=p&clientSecret=c'),
            returnUrl: Uri.parse('https://api.example/payments/return'),
            total: const Money(53420, 'EGP'),
          ),
        ),
      ),
      build: () => DealDetailsViewModel(deals, _QuietRealtime(), 'd1'),
      act: (vm) async {
        await vm.load();
        await vm.pay();
      },
      verify: (vm) {
        expect(vm.state.checkout!.url.host, 'accept.paymob.com');
        expect(vm.state.busy, isNull);
      },
    );

    blocTest<DealDetailsViewModel, DealDetailsState>(
      'opening a dispute sends the reason and details',
      setUp: () =>
          when(
            () => deals.openDispute(
              'd1',
              reason: any(named: 'reason'),
              details: any(named: 'details'),
            ),
          ).thenAnswer(
            (_) async =>
                Ok(DealMappers.deal(dealJson(status: 'disputed', actions: ['withdraw_dispute']))),
          ),
      build: () => DealDetailsViewModel(deals, _QuietRealtime(), 'd1'),
      act: (vm) async {
        await vm.load();
        await vm.openDispute(reason: DisputeReason.notReceived, details: 'Never arrived');
      },
      verify: (vm) {
        expect(vm.state.deal!.status, DealStatus.disputed);
        expect(vm.state.done, DealActionDone.disputed);
        verify(
          () =>
              deals.openDispute('d1', reason: DisputeReason.notReceived, details: 'Never arrived'),
        ).called(1);
      },
    );
  });

  group('PayoutFormViewModel', () {
    late _MockWallet wallet;

    setUp(() => wallet = _MockWallet());

    test('checks amount and destination before sending', () async {
      final vm = PayoutFormViewModel(wallet, _summary)..setAmount(5000);
      await vm.submit();
      expect(
        vm.state.problems,
        containsAll({PayoutField.amount, PayoutField.accountName, PayoutField.walletPhone}),
      );

      vm
        ..setAmount(200000)
        ..setAccountName('Mona')
        ..setWalletPhone('010 0123 4567');
      expect(vm.state.problems, {PayoutField.amount});

      vm
        ..useAll()
        ..setMethod(PayoutMethod.bankAccount);
      expect(vm.state.problems, {PayoutField.bankName, PayoutField.iban});
      verifyNever(() => wallet.requestPayout(any(), idempotencyKey: any(named: 'idempotencyKey')));
      await vm.close();
    });

    test('a retried request reuses one idempotency key', () async {
      final keys = <String>[];
      var calls = 0;
      when(() => wallet.requestPayout(any(), idempotencyKey: any(named: 'idempotencyKey')))
          .thenAnswer((i) async {
            keys.add(i.namedArguments[#idempotencyKey] as String);
            calls++;
            return calls == 1
                ? const Err(NetworkFailure())
                : const Ok(
                    Payout(
                      id: 'p1',
                      status: PayoutStatus.requested,
                      method: PayoutMethod.mobileWallet,
                      amount: Money(50000, 'EGP'),
                      fee: Money(500, 'EGP'),
                      net: Money(49500, 'EGP'),
                    ),
                  );
          });
      final vm = PayoutFormViewModel(wallet, _summary)
        ..setAmount(50000)
        ..setAccountName('Mona')
        ..setWalletPhone('01001234567');

      await vm.submit();
      expect(vm.state.failure, isA<NetworkFailure>());
      expect(vm.state.netMinor, 49500);
      await vm.submit();

      expect(vm.state.result, isNotNull);
      expect(keys.toSet(), hasLength(1));
      await vm.close();
    });
  });
}
