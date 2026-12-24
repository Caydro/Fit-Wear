<?php

namespace App\Services\Money;

use App\Enums\DealKind;
use App\Enums\DealParty;
use App\Enums\DealStatus;
use App\Enums\InvoiceType;
use App\Enums\PaymentStatus;
use App\Exceptions\ApiException;
use App\Models\Deal;
use App\Models\Payment;
use App\Models\PaymentWebhook;
use App\Models\Refund;
use App\Models\User;
use App\Support\Payments\GatewayEvent;
use App\Support\Payments\PaymentGateway;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use RuntimeException;

/**
 * Escrow: the buyer pays through the gateway, FitWear holds the money, and it is released
 * to the seller's wallet (minus commission) when the buyer confirms, or refunded.
 * Every step posts to the ledger with an idempotency key.
 */
class PaymentService
{
    public function __construct(
        private PaymentGateway $gateway,
        private Ledger $ledger,
        private FeeCalculator $fees,
        private InvoiceService $invoices,
    ) {}

    /**
     * Who pays for a deal: the buyer, or for an exchange the side adding the top-up.
     */
    public function payerOf(Deal $deal): ?User
    {
        if ($deal->kind === DealKind::Exchange) {
            if (($deal->top_up_minor ?? 0) <= 0) {
                return null;
            }

            return $deal->top_up_payer === DealParty::Seller ? $deal->seller : $deal->buyer;
        }

        return ($deal->amount_minor ?? 0) > 0 ? $deal->buyer : null;
    }

    /**
     * The open (pending or paid) payment for a deal, if any.
     */
    public function current(Deal $deal): ?Payment
    {
        return Payment::query()->where('deal_id', $deal->id)
            ->whereIn('status', [PaymentStatus::Pending->value, PaymentStatus::Paid->value])
            ->latest('id')->first();
    }

    /**
     * Creates (or reuses) a checkout for the payer. A failed or expired checkout is replaced.
     */
    public function checkout(Deal $deal, User $payer): Payment
    {
        $expected = $this->payerOf($deal);
        if ($expected === null || $expected->id !== $payer->id) {
            throw new ApiException(403, __('messages.payments.not_payer'), 'not_payer');
        }

        $existing = $this->current($deal);
        if ($existing?->status === PaymentStatus::Paid) {
            throw new ApiException(409, __('messages.payments.already_paid'), 'already_paid');
        }
        if ($existing !== null && $existing->expires_at?->isFuture() && $existing->checkout_url !== null) {
            return $existing;
        }
        $existing?->forceFill(['status' => PaymentStatus::Failed, 'failed_at' => now()])->save();

        $isExchange = $deal->kind === DealKind::Exchange;
        $item = $isExchange ? 0 : (int) $deal->amount_minor;
        $topUp = $isExchange ? (int) $deal->top_up_minor : 0;
        $protection = $this->fees->buyerProtection($item + $topUp);
        $payee = $payer->id === $deal->buyer_id ? $deal->seller : $deal->buyer;

        $payment = Payment::query()->create([
            'deal_id' => $deal->id,
            'payer_id' => $payer->id,
            'payee_id' => $payee->id,
            'gateway' => $this->gateway->name(),
            'status' => PaymentStatus::Pending,
            'currency' => $deal->currency,
            'item_minor' => $item,
            'top_up_minor' => $topUp,
            'protection_fee_minor' => $protection['fee_minor'],
            'protection_vat_minor' => $protection['vat_minor'],
            'total_minor' => $item + $topUp + $protection['fee_minor'] + $protection['vat_minor'],
        ]);

        try {
            $session = $this->gateway->createCheckout($payment, $payer, (string) ($deal->item->title ?? 'FitWear item'));
        } catch (RuntimeException $e) {
            report($e);
            $payment->forceFill(['status' => PaymentStatus::Failed, 'failed_at' => now()])->save();
            throw new ApiException(502, __('messages.payments.gateway_down'), 'gateway_unavailable');
        }

        $payment->forceFill([
            'gateway_reference' => $session->reference,
            'checkout_url' => $session->url,
            'expires_at' => $session->expiresAt,
        ])->save();

        return $payment;
    }

    /**
     * Handles a provider callback. Invalid signatures are logged and refused; repeats are ignored.
     * Returns the payment it settled, if any.
     */
    public function handleWebhook(Request $request, callable $onPaid): ?Payment
    {
        $event = $this->gateway->parseWebhook($request);
        if ($event === null) {
            Log::warning('Payment webhook refused', ['gateway' => $this->gateway->name()]);

            return null;
        }

        $inserted = PaymentWebhook::query()->insertOrIgnore([
            'gateway' => $this->gateway->name(),
            'event_key' => $event->eventKey($this->gateway->name()),
            'payload' => json_encode($event->payload),
            'signature_valid' => true,
            'created_at' => now(),
        ]);
        if ($inserted === 0) {
            return null;
        }

        $payment = Payment::query()->where('ulid', $event->paymentReference)->first();
        if ($payment === null || $event->isRefund) {
            $this->markProcessed($event);

            return $payment;
        }

        $settled = $event->success ? $this->markPaid($payment, $event) : $this->markFailed($payment);
        $this->markProcessed($event);
        if ($settled && $event->success) {
            $onPaid($payment->refresh());
        }

        return $payment;
    }

    /**
     * Funds captured: money is held in escrow, our fee and its VAT are booked.
     */
    public function markPaid(Payment $payment, GatewayEvent $event): bool
    {
        return DB::transaction(function () use ($payment, $event): bool {
            $payment = Payment::query()->lockForUpdate()->findOrFail($payment->id);
            if ($payment->status !== PaymentStatus::Pending) {
                return false;
            }
            if ($event->amountMinor !== $payment->total_minor || strcasecmp($event->currency, $payment->currency) !== 0) {
                Log::error('Payment amount mismatch', ['payment' => $payment->ulid]);

                return false;
            }

            $payment->forceFill([
                'status' => PaymentStatus::Paid,
                'paid_at' => now(),
                'gateway_transaction_id' => $event->transactionId,
            ])->save();

            $this->ledger->post('payment_captured', "payment:{$payment->id}:captured", $payment, $payment->currency, [
                [Ledger::GATEWAY_CLEARING, $payment->total_minor, 0],
                [Ledger::ESCROW, 0, $payment->escrowMinor()],
                [Ledger::REVENUE_PROTECTION, 0, $payment->protection_fee_minor],
                [Ledger::VAT_PAYABLE, 0, $payment->protection_vat_minor],
            ]);

            $this->invoices->issue(InvoiceType::Receipt, $payment->payer, $payment->currency, array_values(array_filter([
                $payment->item_minor > 0 ? ['label' => 'item', 'amount_minor' => $payment->item_minor] : null,
                $payment->top_up_minor > 0 ? ['label' => 'top_up', 'amount_minor' => $payment->top_up_minor] : null,
                $payment->protection_fee_minor > 0
                    ? ['label' => 'buyer_protection', 'amount_minor' => $payment->protection_fee_minor, 'vat_minor' => $payment->protection_vat_minor]
                    : null,
            ])), $payment, $payment->deal);

            return true;
        });
    }

    /**
     * The payment didn't go through; the buyer can try again.
     */
    public function markFailed(Payment $payment): bool
    {
        return Payment::query()->whereKey($payment->id)->where('status', PaymentStatus::Pending->value)
            ->update(['status' => PaymentStatus::Failed->value, 'failed_at' => now()]) > 0;
    }

    /**
     * Pays the held money to the payee's wallet. Sales pay commission; exchange top-ups don't.
     * [amountMinor] releases part of it (after a partial refund).
     */
    public function release(Payment $payment, ?int $amountMinor = null): void
    {
        DB::transaction(function () use ($payment, $amountMinor): void {
            $payment = Payment::query()->lockForUpdate()->findOrFail($payment->id);
            if ($payment->status === PaymentStatus::Released || $payment->status === PaymentStatus::Refunded) {
                return;
            }

            $held = $payment->escrowMinor() - $payment->refunded_minor;
            $release = min($amountMinor ?? $held, $held);
            if ($release <= 0) {
                return;
            }

            $itemShare = min($release, max(0, $payment->item_minor - $payment->refunded_minor));
            $commission = $itemShare > 0 ? $this->fees->sellerPreview($itemShare) : ['commission_minor' => 0, 'commission_vat_minor' => 0];
            $toWallet = $release - $commission['commission_minor'] - $commission['commission_vat_minor'];

            $this->ledger->post('escrow_released', "payment:{$payment->id}:released", $payment, $payment->currency, [
                [Ledger::ESCROW, $release, 0],
                [$this->ledger->wallet($payment->payee, $payment->currency), 0, $toWallet],
                [Ledger::REVENUE_COMMISSION, 0, $commission['commission_minor']],
                [Ledger::VAT_PAYABLE, 0, $commission['commission_vat_minor']],
            ]);

            $payment->forceFill(['status' => PaymentStatus::Released, 'released_at' => now()])->save();

            if ($commission['commission_minor'] > 0) {
                $this->invoices->issue(InvoiceType::CommissionInvoice, $payment->payee, $payment->currency, [
                    ['label' => 'commission', 'amount_minor' => $commission['commission_minor'], 'vat_minor' => $commission['commission_vat_minor']],
                ], $payment, $payment->deal);
            }
        });
    }

    /**
     * Refunds the payer through the gateway. A full refund also returns the protection fee.
     * Throws when the gateway refuses, leaving everything unchanged.
     */
    public function refund(Payment $payment, ?int $amountMinor, ?string $reason, ?User $by = null): Refund
    {
        $payment->refresh();
        if ($payment->status !== PaymentStatus::Paid && $payment->status !== PaymentStatus::PartiallyRefunded) {
            throw new ApiException(409, __('messages.payments.not_refundable'), 'not_refundable');
        }

        $held = $payment->escrowMinor() - $payment->refunded_minor;
        $full = $amountMinor === null || $amountMinor >= $held;
        $escrowPart = $full ? $held : $amountMinor;
        $feePart = $full && $payment->refunded_minor === 0 ? $payment->protection_fee_minor : 0;
        $vatPart = $full && $payment->refunded_minor === 0 ? $payment->protection_vat_minor : 0;
        $total = $escrowPart + $feePart + $vatPart;

        $refund = Refund::query()->create([
            'payment_id' => $payment->id,
            'amount_minor' => $total,
            'reason' => $reason,
            'status' => 'pending',
            'created_by' => $by?->id,
        ]);

        $result = $this->gateway->refund($payment, $total);
        if (! $result->success) {
            $refund->forceFill(['status' => 'failed'])->save();
            throw new ApiException(502, __('messages.payments.refund_failed'), 'refund_failed');
        }

        DB::transaction(function () use ($payment, $refund, $result, $escrowPart, $feePart, $vatPart, $total, $full): void {
            $refund->forceFill(['status' => 'succeeded', 'gateway_reference' => $result->reference])->save();
            $this->ledger->post('refund', "refund:{$refund->id}", $refund, $payment->currency, [
                [Ledger::ESCROW, $escrowPart, 0],
                [Ledger::REVENUE_PROTECTION, $feePart, 0],
                [Ledger::VAT_PAYABLE, $vatPart, 0],
                [Ledger::GATEWAY_CLEARING, 0, $total],
            ]);
            $payment->forceFill([
                'refunded_minor' => $payment->refunded_minor + $escrowPart,
                'status' => $full ? PaymentStatus::Refunded : PaymentStatus::PartiallyRefunded,
            ])->save();
        });

        return $refund->refresh();
    }

    /**
     * The payment whose money is held in escrow for this deal, if any.
     */
    public function heldPayment(Deal $deal): ?Payment
    {
        return Payment::query()->where('deal_id', $deal->id)
            ->whereIn('status', [PaymentStatus::Paid->value, PaymentStatus::PartiallyRefunded->value])
            ->latest('id')->first();
    }

    /**
     * Closes checkouts nobody completed (the deal moved to cash or was cancelled).
     */
    public function abandonPending(Deal $deal): void
    {
        Payment::query()->where('deal_id', $deal->id)->where('status', PaymentStatus::Pending->value)
            ->update(['status' => PaymentStatus::Failed->value, 'failed_at' => now()]);
    }

    /**
     * True when money for this deal is being held in escrow right now.
     */
    public function isHeld(Deal $deal): bool
    {
        return Payment::query()->where('deal_id', $deal->id)
            ->whereIn('status', [PaymentStatus::Paid->value, PaymentStatus::PartiallyRefunded->value])->exists();
    }

    private function markProcessed(GatewayEvent $event): void
    {
        PaymentWebhook::query()->where('event_key', $event->eventKey($this->gateway->name()))->update(['processed_at' => now()]);
    }

    /**
     * Deal statuses where the payer can still pay.
     *
     * @return list<DealStatus>
     */
    public static function payableStatuses(): array
    {
        return [DealStatus::AwaitingPayment];
    }
}
