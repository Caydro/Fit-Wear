<?php

namespace Tests\Feature\Api\V1\Money;

use App\Enums\DealStatus;
use App\Enums\DealType;
use App\Enums\DisputeStatus;
use App\Enums\InvoiceType;
use App\Enums\PaymentStatus;
use App\Enums\PayoutMethod;
use App\Enums\PayoutStatus;
use App\Models\Deal;
use App\Models\Invoice;
use App\Models\Item;
use App\Models\LedgerTransaction;
use App\Models\Payment;
use App\Models\Payout;
use App\Models\User;
use App\Services\Deals\DealService;
use App\Services\Money\FeeCalculator;
use App\Services\Money\InvoiceService;
use App\Services\Money\Ledger;
use App\Services\Money\PayoutService;
use App\Services\Settings\AppSettings;
use App\Support\Payments\FakeGateway;
use App\Support\Payments\PaymentGateway;
use App\Support\Payments\PaymobGateway;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\URL;
use InvalidArgumentException;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class MoneyTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        app(AppSettings::class)->set('payments_enabled', true);
    }

    /**
     * An accepted purchase waiting for in-app payment.
     *
     * @return array{0: Deal, 1: User, 2: User}
     */
    private function awaitingPayment(int $price = 50000, bool $shipping = false): array
    {
        $item = Item::factory()->active()->create(['price_minor' => $price, 'delivery_shipping' => $shipping, 'shipping_paid_by' => $shipping ? 'buyer' : null]);
        $buyer = User::factory()->withVerifiedPhone()->create();
        $this->actingAsMember($buyer);
        $id = $this->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->json('data.id');
        $this->actingAsMember($item->user);
        $this->postJson("/api/v1/deals/{$id}/accept")->assertOk();
        $this->actingAsMember($buyer);
        $this->postJson("/api/v1/deals/{$id}/arrange", ['delivery_method' => $shipping ? 'shipping' : 'meetup', 'payment_method' => 'in_app'])
            ->assertOk()
            ->assertJsonPath('data.status', 'awaiting_payment')
            ->assertJsonPath('data.actions', ['pay', 'arrange', 'cancel']);

        return [Deal::query()->where('ulid', $id)->firstOrFail(), $buyer, $item->user];
    }

    /**
     * Pays through the fake checkout exactly like a buyer would: open checkout, press Pay.
     */
    private function pay(Deal $deal): Payment
    {
        $url = $this->postJson("/api/v1/deals/{$deal->ulid}/pay")->assertOk()->json('data.checkout_url');
        $this->get($url)->assertOk()->assertSee('Test checkout');
        $payment = Payment::query()->where('deal_id', $deal->id)->latest('id')->firstOrFail();
        $complete = URL::temporarySignedRoute('v1.payments.fake.complete', now()->addMinutes(5), ['payment' => $payment->ulid, 'success' => 1]);
        $this->post($complete)->assertRedirect(route('v1.payments.return'));

        return $payment->refresh();
    }

    public function test_the_ledger_refuses_unbalanced_postings_and_ignores_repeats(): void
    {
        $ledger = app(Ledger::class);

        try {
            $ledger->post('test', 'k1', null, 'EGP', [[Ledger::BANK, 100, 0], [Ledger::ESCROW, 0, 90]]);
            $this->fail('Unbalanced posting was accepted.');
        } catch (InvalidArgumentException) {
            $this->assertSame(0, $ledger->trialBalanceDifference());
        }

        $first = $ledger->post('test', 'k2', null, 'EGP', [[Ledger::BANK, 100, 0], [Ledger::ESCROW, 0, 100]]);
        $again = $ledger->post('test', 'k2', null, 'EGP', [[Ledger::BANK, 100, 0], [Ledger::ESCROW, 0, 100]]);
        $this->assertTrue($first->is($again));
        $this->assertSame(100, $ledger->systemBalance(Ledger::ESCROW, 'EGP'));
    }

    public function test_escrow_holds_the_payment_then_pays_the_seller_minus_commission(): void
    {
        [$deal, $buyer, $seller] = $this->awaitingPayment();
        $payment = $this->pay($deal);

        $fees = app(FeeCalculator::class);
        $protection = $fees->buyerProtection(50000);
        $this->assertSame(PaymentStatus::Paid, $payment->status);
        $this->assertSame(50000 + $protection['fee_minor'] + $protection['vat_minor'], $payment->total_minor);
        $this->assertSame(DealStatus::Scheduled, $deal->refresh()->status);

        $ledger = app(Ledger::class);
        $this->assertSame(50000, $ledger->systemBalance(Ledger::ESCROW, 'EGP'));
        $this->assertSame(1, Invoice::query()->where('user_id', $buyer->id)->where('type', InvoiceType::Receipt->value)->count());

        $this->getJson("/api/v1/deals/{$deal->ulid}")
            ->assertJsonPath('data.payment.status', 'paid')
            ->assertJsonPath('data.actions', ['arrange', 'confirm_received', 'dispute', 'cancel']);
        $this->postJson("/api/v1/deals/{$deal->ulid}/received")->assertJsonPath('data.status', 'completed');

        $expected = $fees->sellerPreview(50000)['seller_receives_minor'];
        $this->assertSame(0, $ledger->systemBalance(Ledger::ESCROW, 'EGP'));
        $this->assertSame($expected, $ledger->balance($ledger->wallet($seller, 'EGP')));
        $this->assertSame(1, Invoice::query()->where('user_id', $seller->id)->where('type', InvoiceType::CommissionInvoice->value)->count());
        $this->assertSame(0, $ledger->trialBalanceDifference());

        $this->actingAsMember($seller);
        $this->getJson('/api/v1/me/wallet')->assertJsonPath('data.available_minor', $expected)->assertJsonPath('data.pending_minor', 0);
        $this->getJson('/api/v1/me/wallet/transactions')->assertJsonPath('data.0.type', 'escrow_released');
    }

    public function test_webhooks_need_a_valid_signature_and_repeats_change_nothing(): void
    {
        [$deal] = $this->awaitingPayment();
        $this->postJson("/api/v1/deals/{$deal->ulid}/pay")->assertOk();
        $payment = Payment::query()->where('deal_id', $deal->id)->firstOrFail();
        $body = json_encode(['transaction_id' => 't1', 'reference' => $payment->ulid, 'success' => true, 'amount_minor' => $payment->total_minor, 'currency' => 'EGP']);

        $this->call('POST', '/api/v1/payments/webhooks/fake', [], [], [], ['CONTENT_TYPE' => 'application/json', 'HTTP_X_FAKE_SIGNATURE' => 'forged'], $body)->assertStatus(401);
        $this->assertSame(PaymentStatus::Pending, $payment->refresh()->status);

        $signature = app(PaymentGateway::class)->sign($body);
        foreach ([1, 2] as $_) {
            $this->call('POST', '/api/v1/payments/webhooks/fake', [], [], [], ['CONTENT_TYPE' => 'application/json', 'HTTP_X_FAKE_SIGNATURE' => $signature], $body)->assertOk();
        }
        $this->assertSame(PaymentStatus::Paid, $payment->refresh()->status);
        $this->assertSame(1, LedgerTransaction::query()->where('type', 'payment_captured')->count());
    }

    public function test_a_wrong_amount_is_not_accepted_as_payment(): void
    {
        [$deal] = $this->awaitingPayment();
        $this->postJson("/api/v1/deals/{$deal->ulid}/pay")->assertOk();
        $payment = Payment::query()->where('deal_id', $deal->id)->firstOrFail();
        $body = json_encode(['transaction_id' => 't9', 'reference' => $payment->ulid, 'success' => true, 'amount_minor' => 100, 'currency' => 'EGP']);
        $signature = app(PaymentGateway::class)->sign($body);

        $this->call('POST', '/api/v1/payments/webhooks/fake', [], [], [], ['CONTENT_TYPE' => 'application/json', 'HTTP_X_FAKE_SIGNATURE' => $signature], $body)->assertOk();
        $this->assertSame(PaymentStatus::Pending, $payment->refresh()->status);
        $this->assertSame(DealStatus::AwaitingPayment, $deal->refresh()->status);
    }

    public function test_cancelling_a_paid_deal_refunds_everything(): void
    {
        [$deal, , $seller] = $this->awaitingPayment();
        $payment = $this->pay($deal);

        $this->actingAsMember($seller);
        $this->postJson("/api/v1/deals/{$deal->ulid}/cancel", ['reason' => 'Damaged'])->assertJsonPath('data.status', 'cancelled');

        $ledger = app(Ledger::class);
        $this->assertSame(PaymentStatus::Refunded, $payment->refresh()->status);
        $this->assertSame(0, $ledger->systemBalance(Ledger::ESCROW, 'EGP'));
        $this->assertSame(0, $ledger->systemBalance(Ledger::GATEWAY_CLEARING, 'EGP'));
        $this->assertSame(0, $ledger->systemBalance(Ledger::REVENUE_PROTECTION, 'EGP'));
        $this->assertSame(0, $ledger->trialBalanceDifference());
    }

    public function test_only_the_payer_can_pay_and_only_once(): void
    {
        [$deal, , $seller] = $this->awaitingPayment();
        $this->actingAsMember($seller);
        $this->postJson("/api/v1/deals/{$deal->ulid}/pay")->assertForbidden();

        $buyer = $deal->buyer;
        $this->actingAsMember($buyer);
        $this->pay($deal);
        $this->postJson("/api/v1/deals/{$deal->ulid}/pay")->assertStatus(409);
    }

    public function test_disputes_hold_the_money_until_an_admin_splits_it(): void
    {
        [$deal, $buyer, $seller] = $this->awaitingPayment();
        $this->pay($deal);

        $this->postJson("/api/v1/deals/{$deal->ulid}/dispute", ['reason' => 'not_as_described', 'details' => 'Stain on the sleeve'])
            ->assertOk()
            ->assertJsonPath('data.status', 'disputed')
            ->assertJsonPath('data.actions', ['withdraw_dispute'])
            ->assertJsonPath('data.dispute.opened_by_me', true);
        $this->postJson("/api/v1/deals/{$deal->ulid}/received")->assertStatus(409);
        $this->actingAsMember($seller);
        $this->postJson("/api/v1/deals/{$deal->ulid}/cancel")->assertStatus(409);

        $admin = User::factory()->create();
        app(DealService::class)->resolveDispute($admin, $deal, DisputeStatus::ResolvedSplit, 10000, 'Partial refund for the stain');

        $ledger = app(Ledger::class);
        $this->assertSame(DealStatus::Completed, $deal->refresh()->status);
        $this->assertSame(0, $ledger->systemBalance(Ledger::ESCROW, 'EGP'));
        $this->assertSame(app(FeeCalculator::class)->sellerPreview(40000)['seller_receives_minor'], $ledger->balance($ledger->wallet($seller, 'EGP')));
        $this->assertSame(0, $ledger->trialBalanceDifference());
        $this->assertSame(PaymentStatus::Released, Payment::query()->where('deal_id', $deal->id)->first()->status);
        $this->assertNotNull($buyer);
    }

    public function test_a_paid_shipped_sale_completes_on_its_own_after_the_wait(): void
    {
        [$deal, , $seller] = $this->awaitingPayment(30000, shipping: true);
        $this->pay($deal);
        $this->actingAsMember($seller);
        $this->postJson("/api/v1/deals/{$deal->ulid}/ship")->assertJsonPath('data.status', 'shipped');

        $this->travel(4)->days();
        $this->artisan('deals:process')->assertSuccessful();

        $this->assertSame(DealStatus::Completed, $deal->refresh()->status);
        $ledger = app(Ledger::class);
        $this->assertGreaterThan(0, $ledger->balance($ledger->wallet($seller, 'EGP')));
    }

    public function test_payouts_debit_the_wallet_once_and_can_be_reversed_or_paid(): void
    {
        $member = User::factory()->withVerifiedPhone()->create();
        $ledger = app(Ledger::class);
        $ledger->post('test_credit', 'credit-1', null, 'EGP', [[Ledger::ESCROW, 100000, 0], [$ledger->wallet($member, 'EGP'), 0, 100000]]);
        $ledger->post('test_credit', 'credit-0', null, 'EGP', [[Ledger::GATEWAY_CLEARING, 100000, 0], [Ledger::ESCROW, 0, 100000]]);
        $this->actingAsMember($member);

        $this->postJson('/api/v1/me/payouts', ['amount_minor' => 10, 'method' => 'mobile_wallet', 'account_name' => 'Mona', 'wallet_phone' => '01001234567'])
            ->assertStatus(422)->assertJsonValidationErrors('amount_minor');
        $this->postJson('/api/v1/me/payouts', ['amount_minor' => 60000, 'method' => 'bank_account', 'account_name' => 'Mona', 'bank_name' => 'CIB', 'iban' => 'EG'.str_repeat('1', 27)])
            ->assertCreated()
            ->assertJsonPath('data.status', 'requested')
            ->assertJsonPath('data.destination_hint', '•••1111');
        $this->postJson('/api/v1/me/payouts', ['amount_minor' => 60000, 'method' => 'mobile_wallet', 'account_name' => 'Mona', 'wallet_phone' => '01001234567'])
            ->assertStatus(422)->assertJsonValidationErrors('amount_minor');
        $this->assertSame(40000, $ledger->balance($ledger->wallet($member, 'EGP')));

        $service = app(PayoutService::class);
        $admin = User::factory()->create();
        $payout = Payout::query()->firstOrFail();
        $service->reverse($payout, $admin, PayoutStatus::Rejected, 'IBAN name mismatch');
        $this->assertSame(100000, $ledger->balance($ledger->wallet($member, 'EGP')));

        $second = $service->request($member, 50000, PayoutMethod::MobileWallet, ['account_name' => 'Mona', 'wallet_phone' => '01001234567']);
        $service->approve($second, $admin);
        $service->markPaid($second->refresh(), $admin, 'TRX-1');
        $this->assertSame(PayoutStatus::Paid, $second->refresh()->status);
        $this->assertSame(0, $ledger->systemBalance(Ledger::PAYOUTS_IN_TRANSIT, 'EGP'));
        $this->assertSame(0, $ledger->trialBalanceDifference());
        $this->getJson('/api/v1/me/payouts')->assertJsonCount(2, 'data');
    }

    public function test_invoice_numbers_are_sequential_and_downloads_are_signed(): void
    {
        $member = User::factory()->create();
        $service = app(InvoiceService::class);
        $first = $service->issue(InvoiceType::Receipt, $member, 'EGP', [['label' => 'item', 'amount_minor' => 1000]]);
        $second = $service->issue(InvoiceType::Receipt, $member, 'EGP', [['label' => 'buyer_protection', 'amount_minor' => 100, 'vat_minor' => 14]]);

        $year = now()->format('Y');
        $this->assertSame("FW-{$year}-000001", $first->number);
        $this->assertSame("FW-{$year}-000002", $second->number);
        $this->assertSame(114, $second->total_minor);

        $this->actingAsMember($member);
        $url = $this->getJson("/api/v1/me/invoices/{$second->number}/link")->assertOk()->json('data.url');
        $this->get($url)->assertOk()->assertHeader('content-type', 'application/pdf');
        $this->get("/api/v1/invoices/{$second->number}/download")->assertForbidden();

        $this->actingAsMember(User::factory()->create());
        $this->getJson("/api/v1/me/invoices/{$second->number}/link")->assertNotFound();
    }

    public function test_paymob_creates_an_intention_and_verifies_callbacks(): void
    {
        $gateway = new PaymobGateway('https://accept.paymob.com', 'sk_test', 'egy_pk_test', 'hmac_secret', [111, 222], 'payments@fitwear.app', 3600);
        Http::fake(['accept.paymob.com/v1/intention/' => Http::response(['id' => 'pi_test_1', 'client_secret' => 'csk_1'], 201)]);

        $deal = Deal::factory()->create();
        $payment = Payment::query()->create([
            'deal_id' => $deal->id, 'payer_id' => $deal->buyer_id, 'payee_id' => $deal->seller_id, 'gateway' => 'paymob',
            'status' => PaymentStatus::Pending, 'currency' => 'EGP', 'item_minor' => 50000, 'protection_fee_minor' => 1500,
            'protection_vat_minor' => 210, 'total_minor' => 51710,
        ]);
        $session = $gateway->createCheckout($payment, $deal->buyer, 'Denim jacket');

        $this->assertSame('https://accept.paymob.com/unifiedcheckout/?publicKey=egy_pk_test&clientSecret=csk_1', $session->url);
        Http::assertSent(fn ($request) => $request->hasHeader('Authorization', 'Token sk_test')
            && $request['amount'] === 51710
            && array_sum(array_column($request['items'], 'amount')) === 51710
            && $request['special_reference'] === $payment->ulid
            && $request['payment_methods'] === [111, 222]);

        $obj = [
            'id' => 9001, 'amount_cents' => 51710, 'created_at' => '2026-12-22T10:00:00.000000', 'currency' => 'EGP',
            'error_occured' => false, 'has_parent_transaction' => false, 'integration_id' => 111, 'is_3d_secure' => true,
            'is_auth' => false, 'is_capture' => false, 'is_refunded' => false, 'is_standalone_payment' => true,
            'is_voided' => false, 'order' => ['id' => 77, 'merchant_order_id' => $payment->ulid], 'owner' => 5, 'pending' => false,
            'source_data' => ['pan' => '2346', 'sub_type' => 'MasterCard', 'type' => 'card'], 'success' => true,
        ];
        $hmac = $gateway->hmac($obj);
        $good = Request::create('/webhook?hmac='.$hmac, 'POST', ['type' => 'TRANSACTION', 'obj' => $obj]);
        $bad = Request::create('/webhook?hmac=deadbeef', 'POST', ['type' => 'TRANSACTION', 'obj' => $obj]);

        $event = $gateway->parseWebhook($good);
        $this->assertNotNull($event);
        $this->assertSame($payment->ulid, $event->paymentReference);
        $this->assertTrue($event->success);
        $this->assertNull($gateway->parseWebhook($bad));
    }

    public function test_the_fake_gateway_is_refused_in_production(): void
    {
        $this->app->detectEnvironment(fn () => 'production');
        $this->app->forgetInstance(PaymentGateway::class);

        $this->expectException(\RuntimeException::class);
        $this->app->make(PaymentGateway::class);
    }

    public function test_exchange_top_ups_are_paid_by_the_side_that_adds_them(): void
    {
        $target = Item::factory()->active()->create(['deal_type' => DealType::Exchange, 'price_minor' => null]);
        $buyer = User::factory()->withVerifiedPhone()->create();
        $mine = Item::factory()->active()->for($buyer)->create();
        $this->actingAsMember($buyer);
        $id = $this->postJson("/api/v1/items/{$target->ulid}/deals", ['kind' => 'exchange', 'offered_item_ids' => [$mine->ulid], 'top_up_minor' => 8000, 'top_up_payer' => 'seller'])->json('data.id');
        $this->actingAsMember($target->user);
        $this->postJson("/api/v1/deals/{$id}/accept");
        $this->actingAsMember($buyer);
        $this->postJson("/api/v1/deals/{$id}/arrange", ['delivery_method' => 'meetup', 'payment_method' => 'in_app'])->assertJsonPath('data.actions', ['arrange', 'cancel']);
        $this->postJson("/api/v1/deals/{$id}/pay")->assertForbidden();

        $this->actingAsMember($target->user);
        $this->getJson("/api/v1/deals/{$id}")->assertJsonPath('data.actions', ['pay', 'cancel']);
        $this->postJson("/api/v1/deals/{$id}/pay")->assertOk()->assertJsonPath('data.total.amount_minor', 8000 + array_sum(app(FeeCalculator::class)->buyerProtection(8000)));
        $this->assertInstanceOf(FakeGateway::class, app(PaymentGateway::class));
    }
}
