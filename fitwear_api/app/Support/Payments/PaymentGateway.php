<?php

namespace App\Support\Payments;

use App\Models\Payment;
use App\Models\User;
use Illuminate\Http\Request;

/**
 * A payment provider behind one interface, so it can be swapped by binding another.
 * The app never sees card numbers: buyers pay on the provider's hosted checkout, and a
 * payment counts as paid only when the provider's signed webhook says so.
 */
interface PaymentGateway
{
    /**
     * The name used in the webhook address.
     */
    public function name(): string;

    /**
     * Opens a payment page at the provider.
     */
    public function createCheckout(Payment $payment, User $payer, string $description): CheckoutSession;

    /**
     * The verified event in a webhook request, or null when the signature is wrong or the
     * event is not final yet.
     */
    public function parseWebhook(Request $request): ?GatewayEvent;

    /**
     * Gives money back to the buyer.
     */
    public function refund(Payment $payment, int $amountMinor): RefundResult;
}
