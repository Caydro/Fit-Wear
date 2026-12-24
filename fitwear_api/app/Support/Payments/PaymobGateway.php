<?php

namespace App\Support\Payments;

use App\Models\Payment;
use App\Models\User;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;
use RuntimeException;

/**
 * Paymob (Egypt): Intention API + Unified Checkout, HMAC-verified transaction callbacks,
 * refunds through the acceptance API. Endpoints and the HMAC field order follow Paymob's
 * developer documentation and official Postman collections.
 */
class PaymobGateway implements PaymentGateway
{
    private const TIMEOUT_SECONDS = 15;

    /** The Transaction Processed callback HMAC fields, in Paymob's documented order. */
    private const HMAC_FIELDS = [
        'amount_cents', 'created_at', 'currency', 'error_occured', 'has_parent_transaction', 'id',
        'integration_id', 'is_3d_secure', 'is_auth', 'is_capture', 'is_refunded', 'is_standalone_payment',
        'is_voided', 'order.id', 'owner', 'pending', 'source_data.pan', 'source_data.sub_type',
        'source_data.type', 'success',
    ];

    /**
     * @param  list<int>  $integrationIds
     */
    public function __construct(
        private string $baseUrl,
        private string $secretKey,
        private string $publicKey,
        private string $hmacSecret,
        private array $integrationIds,
        private string $fallbackEmail,
        private int $checkoutTtlSeconds,
    ) {}

    /**
     * The name used in the webhook address.
     */
    public function name(): string
    {
        return 'paymob';
    }

    /**
     * Creates a payment at Paymob and returns its hosted page. Card data never reaches us.
     */
    public function createCheckout(Payment $payment, User $payer, string $description): CheckoutSession
    {
        $name = trim((string) $payer->name);
        $first = Str::of($name)->before(' ')->limit(50, '')->toString() ?: 'FitWear';
        $last = Str::of($name)->after(' ')->limit(50, '')->toString();
        $last = $last === '' || $last === $first ? 'Member' : $last;

        try {
            $response = Http::withHeaders(['Authorization' => 'Token '.$this->secretKey])
                ->acceptJson()
                ->timeout(self::TIMEOUT_SECONDS)
                ->post($this->baseUrl.'/v1/intention/', [
                    'amount' => $payment->total_minor,
                    'currency' => $payment->currency,
                    'payment_methods' => $this->integrationIds,
                    // Paymob requires the items to add up to the amount exactly.
                    'items' => array_values(array_filter([
                        ['name' => Str::limit($description, 47, '...'), 'amount' => $payment->escrowMinor(), 'quantity' => 1],
                        $payment->protection_fee_minor + $payment->protection_vat_minor > 0
                            ? ['name' => 'Buyer protection', 'amount' => $payment->protection_fee_minor + $payment->protection_vat_minor, 'quantity' => 1]
                            : null,
                    ])),
                    'billing_data' => [
                        'first_name' => $first,
                        'last_name' => $last,
                        'email' => $payer->email ?: $this->fallbackEmail,
                        'phone_number' => $payer->phone ?: 'NA',
                    ],
                    'special_reference' => $payment->ulid,
                    'notification_url' => route('v1.payments.webhook', ['gateway' => 'paymob']),
                    'redirection_url' => route('v1.payments.return'),
                    'expiration' => $this->checkoutTtlSeconds,
                ]);
        } catch (ConnectionException $e) {
            throw new RuntimeException('Paymob is unreachable.', previous: $e);
        }

        if ($response->failed() || ! is_string($response->json('client_secret'))) {
            throw new RuntimeException('Paymob refused the checkout ('.$response->status().').');
        }

        return new CheckoutSession(
            reference: (string) $response->json('id'),
            url: $this->baseUrl.'/unifiedcheckout/?'.http_build_query([
                'publicKey' => $this->publicKey,
                'clientSecret' => $response->json('client_secret'),
            ]),
            expiresAt: now()->addSeconds($this->checkoutTtlSeconds),
        );
    }

    /**
     * Checks Paymob's signature first; anything unsigned is refused.
     */
    public function parseWebhook(Request $request): ?GatewayEvent
    {
        $obj = $request->input('obj');
        $received = (string) $request->query('hmac', '');
        if (! is_array($obj) || $received === '' || $request->input('type') !== 'TRANSACTION') {
            return null;
        }

        if (! hash_equals($this->hmac($obj), strtolower($received))) {
            return null;
        }

        // Pending transactions get a second, final callback later.
        if (($obj['pending'] ?? false) === true) {
            return null;
        }

        return new GatewayEvent(
            transactionId: (string) $obj['id'],
            paymentReference: (string) data_get($obj, 'order.merchant_order_id', ''),
            success: ($obj['success'] ?? false) === true,
            amountMinor: (int) ($obj['amount_cents'] ?? 0),
            currency: (string) ($obj['currency'] ?? ''),
            isRefund: ($obj['is_refunded'] ?? false) === true || ($obj['is_refund'] ?? false) === true,
            payload: $obj,
        );
    }

    /**
     * Asks Paymob to give money back.
     */
    public function refund(Payment $payment, int $amountMinor): RefundResult
    {
        try {
            $response = Http::withHeaders(['Authorization' => 'Token '.$this->secretKey])
                ->acceptJson()
                ->timeout(self::TIMEOUT_SECONDS)
                ->post($this->baseUrl.'/api/acceptance/void_refund/refund', [
                    'transaction_id' => (int) $payment->gateway_transaction_id,
                    'amount_cents' => $amountMinor,
                ]);
        } catch (ConnectionException) {
            return new RefundResult(false, error: 'unreachable');
        }

        return $response->successful()
            ? new RefundResult(true, isset($response['id']) ? (string) $response['id'] : null)
            : new RefundResult(false, error: 'http_'.$response->status());
    }

    /**
     * HMAC-SHA512 over the documented fields of the callback object.
     *
     * @param  array<string, mixed>  $obj
     */
    public function hmac(array $obj): string
    {
        $concatenated = '';
        foreach (self::HMAC_FIELDS as $field) {
            $value = data_get($obj, $field);
            $concatenated .= match (true) {
                is_bool($value) => $value ? 'true' : 'false',
                $value === null => '',
                default => (string) $value,
            };
        }

        return hash_hmac('sha512', $concatenated, $this->hmacSecret);
    }
}
