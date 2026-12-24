<?php

namespace App\Services\Money;

use App\Enums\FeeKey;
use App\Enums\PaymentStatus;
use App\Enums\PayoutMethod;
use App\Enums\PayoutStatus;
use App\Exceptions\ApiException;
use App\Models\LedgerAccount;
use App\Models\Payment;
use App\Models\Payout;
use App\Models\User;
use App\Services\Settings\FeeSettings;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Wallet balances and withdrawals. The wallet is debited when a payout is requested, so
 * the same money can't be requested twice; a rejected or failed payout reverses it.
 */
class PayoutService
{
    public function __construct(private Ledger $ledger, private FeeSettings $fees) {}

    /**
     * @return array{currency: string, available_minor: int, pending_minor: int, payout_minimum_minor: int, payout_fee_minor: int}
     */
    public function summary(User $user): array
    {
        $currency = (string) config('fitwear.currency.code');
        $fees = $this->fees->current();
        $pending = Payment::query()
            ->where('payee_id', $user->id)
            ->whereIn('status', [PaymentStatus::Paid->value, PaymentStatus::PartiallyRefunded->value])
            ->get(['item_minor', 'top_up_minor', 'refunded_minor'])
            ->sum(fn (Payment $p): int => $p->item_minor + $p->top_up_minor - $p->refunded_minor);

        return [
            'currency' => $currency,
            'available_minor' => $this->ledger->balance($this->ledger->wallet($user, $currency)),
            'pending_minor' => (int) $pending,
            'payout_minimum_minor' => $fees[FeeKey::PayoutMinimumMinor->value],
            'payout_fee_minor' => $fees[FeeKey::PayoutFeeMinor->value],
        ];
    }

    /**
     * @param  array<string, string>  $destination
     */
    public function request(User $user, int $amountMinor, PayoutMethod $method, array $destination): Payout
    {
        $currency = (string) config('fitwear.currency.code');
        $fees = $this->fees->current();
        $fee = $fees[FeeKey::PayoutFeeMinor->value];
        $minimum = $fees[FeeKey::PayoutMinimumMinor->value];

        if ($amountMinor < $minimum || $amountMinor <= $fee) {
            throw ValidationException::withMessages(['amount_minor' => __('messages.payouts.below_minimum', ['minimum' => $minimum])]);
        }

        return DB::transaction(function () use ($user, $amountMinor, $method, $destination, $currency, $fee): Payout {
            // Lock the wallet so two requests can't both spend the same balance.
            $wallet = LedgerAccount::query()->whereKey($this->ledger->wallet($user, $currency)->id)->lockForUpdate()->firstOrFail();
            if ($this->ledger->balance($wallet) < $amountMinor) {
                throw ValidationException::withMessages(['amount_minor' => __('messages.payouts.insufficient')]);
            }

            $paidBefore = Payout::query()->where('user_id', $user->id)->where('status', PayoutStatus::Paid->value)->count();
            $payout = Payout::query()->create([
                'user_id' => $user->id,
                'amount_minor' => $amountMinor,
                'fee_minor' => $fee,
                'currency' => $currency,
                'method' => $method,
                'destination' => $destination,
                'status' => $paidBefore >= (int) config('fitwear.payments.manual_payouts') ? PayoutStatus::Approved : PayoutStatus::Requested,
            ]);

            $this->ledger->post('payout_requested', "payout:{$payout->id}:requested", $payout, $currency, [
                [$wallet, $amountMinor, 0],
                [Ledger::PAYOUTS_IN_TRANSIT, 0, $amountMinor - $fee],
                [Ledger::REVENUE_PAYOUT_FEES, 0, $fee],
            ]);

            return $payout;
        });
    }

    /**
     * An admin allows the withdrawal.
     */
    public function approve(Payout $payout, User $admin): Payout
    {
        return $this->transition($payout, [PayoutStatus::Requested], function (Payout $p) use ($admin): void {
            $p->forceFill(['status' => PayoutStatus::Approved, 'reviewed_by' => $admin->id, 'reviewed_at' => now()])->save();
        });
    }

    /**
     * Money sent to the member's bank or wallet outside the app.
     */
    public function markPaid(Payout $payout, User $admin, ?string $reference): Payout
    {
        return $this->transition($payout, [PayoutStatus::Approved], function (Payout $p) use ($admin, $reference): void {
            $p->forceFill(['status' => PayoutStatus::Paid, 'paid_at' => now(), 'reference' => $reference, 'reviewed_by' => $p->reviewed_by ?? $admin->id])->save();
            $this->ledger->post('payout_paid', "payout:{$p->id}:paid", $p, $p->currency, [
                [Ledger::PAYOUTS_IN_TRANSIT, $p->netMinor(), 0],
                [Ledger::BANK, 0, $p->netMinor()],
            ]);
        });
    }

    /**
     * Rejected by an admin, or failed at the bank: the full amount (fee included) goes back to the wallet.
     */
    public function reverse(Payout $payout, User $admin, PayoutStatus $outcome, ?string $note): Payout
    {
        return $this->transition($payout, [PayoutStatus::Requested, PayoutStatus::Approved], function (Payout $p) use ($admin, $outcome, $note): void {
            $p->forceFill(['status' => $outcome, 'reviewed_by' => $admin->id, 'reviewed_at' => now(), 'note' => $note])->save();
            $this->ledger->post('payout_reversed', "payout:{$p->id}:reversed", $p, $p->currency, [
                [Ledger::PAYOUTS_IN_TRANSIT, $p->netMinor(), 0],
                [Ledger::REVENUE_PAYOUT_FEES, $p->fee_minor, 0],
                [$this->ledger->wallet($p->user, $p->currency), 0, $p->amount_minor],
            ]);
        });
    }

    /**
     * @param  list<PayoutStatus>  $from
     */
    private function transition(Payout $payout, array $from, callable $change): Payout
    {
        return DB::transaction(function () use ($payout, $from, $change): Payout {
            $fresh = Payout::query()->lockForUpdate()->findOrFail($payout->id);
            if (! in_array($fresh->status, $from, true)) {
                throw new ApiException(409, __('messages.payouts.invalid_transition'), 'invalid_transition');
            }
            $change($fresh);

            return $fresh->refresh();
        });
    }
}
