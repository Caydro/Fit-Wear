<?php

namespace App\Support\Payments;

use App\Models\Payment;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\URL;

/**
 * Development and test gateway: a signed local page with "Pay" and "Decline" buttons that
 * posts a signed webhook back, so the whole escrow flow can be tried without a provider.
 * Refused in production.
 */
class FakeGateway implements PaymentGateway
{
    public const SIGNATURE_HEADER = 'X-Fake-Signature';

    public function __construct(private string $secret, private int $checkoutTtlSeconds) {}

    public function name(): string
    {
        return 'fake';
    }

    public function createCheckout(Payment $payment, User $payer, string $description): CheckoutSession
    {
        $expires = now()->addSeconds($this->checkoutTtlSeconds);

        return new CheckoutSession(
            reference: 'fake_'.$payment->ulid,
            url: URL::temporarySignedRoute('v1.payments.fake.show', $expires, ['payment' => $payment->ulid]),
            expiresAt: $expires,
        );
    }

    public function parseWebhook(Request $request): ?GatewayEvent
    {
        $signature = (string) $request->header(self::SIGNATURE_HEADER, '');
        if ($signature === '' || ! hash_equals($this->sign($request->getContent()), $signature)) {
            return null;
        }

        return new GatewayEvent(
            transactionId: (string) $request->input('transaction_id'),
            paymentReference: (string) $request->input('reference'),
            success: (bool) $request->input('success'),
            amountMinor: (int) $request->input('amount_minor'),
            currency: (string) $request->input('currency'),
            isRefund: false,
            payload: $request->all(),
        );
    }

    public function refund(Payment $payment, int $amountMinor): RefundResult
    {
        return new RefundResult(true, 'fake_refund_'.$payment->ulid.'_'.$amountMinor);
    }

    public function sign(string $body): string
    {
        return hash_hmac('sha256', $body, $this->secret);
    }
}
