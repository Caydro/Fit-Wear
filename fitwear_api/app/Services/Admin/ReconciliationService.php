<?php

namespace App\Services\Admin;

use App\Enums\PaymentStatus;
use App\Enums\PayoutStatus;
use App\Models\LedgerAccount;
use App\Models\LedgerTransaction;
use App\Models\Payment;
use App\Models\Payout;
use App\Models\ReconciliationRun;
use App\Services\Money\Ledger;

/**
 * Daily checks that the books agree with the records they come from. Any difference is
 * saved for the admin dashboard. (Comparing with the gateway's settlement files needs the
 * provider's settlement export, which is account-specific; see MILESTONE_8_NOTES.)
 */
class ReconciliationService
{
    public function __construct(private Ledger $ledger) {}

    /**
     * Compares payments, withdrawals and the books, and saves what doesn't match.
     */
    public function run(): ReconciliationRun
    {
        $currency = (string) config('fitwear.currency.code');
        $issues = [];

        $difference = $this->ledger->trialBalanceDifference();
        if ($difference !== 0) {
            $issues[] = ['check' => 'trial_balance', 'difference_minor' => $difference];
        }

        $escrow = $this->ledger->systemBalance(Ledger::ESCROW, $currency);
        $held = (int) Payment::query()
            ->whereIn('status', [PaymentStatus::Paid->value, PaymentStatus::PartiallyRefunded->value])
            ->selectRaw('COALESCE(SUM(item_minor + top_up_minor - refunded_minor), 0) as held')
            ->value('held');
        if ($escrow !== $held) {
            $issues[] = ['check' => 'escrow_vs_payments', 'ledger_minor' => $escrow, 'payments_minor' => $held];
        }

        $inTransit = $this->ledger->systemBalance(Ledger::PAYOUTS_IN_TRANSIT, $currency);
        $openPayouts = (int) Payout::query()
            ->whereIn('status', [PayoutStatus::Requested->value, PayoutStatus::Approved->value])
            ->selectRaw('COALESCE(SUM(amount_minor - fee_minor), 0) as open_total')
            ->value('open_total');
        if ($inTransit !== $openPayouts) {
            $issues[] = ['check' => 'payouts_in_transit', 'ledger_minor' => $inTransit, 'payouts_minor' => $openPayouts];
        }

        foreach (LedgerAccount::query()->where('code', 'like', 'wallet:%')->get() as $wallet) {
            $balance = $this->ledger->balance($wallet);
            if ($balance < 0) {
                $issues[] = ['check' => 'negative_wallet', 'user_id' => $wallet->user_id, 'balance_minor' => $balance];
            }
        }

        $captured = LedgerTransaction::query()->where('type', 'payment_captured')->pluck('reference_id');
        $missing = Payment::query()->whereNotNull('paid_at')->whereNotIn('id', $captured)->pluck('ulid');
        foreach ($missing as $paymentId) {
            $issues[] = ['check' => 'paid_without_capture', 'payment' => $paymentId];
        }

        return ReconciliationRun::query()->create([
            'status' => $issues === [] ? 'ok' : 'issues',
            'issues' => $issues,
            'totals' => [
                'escrow_minor' => $escrow,
                'payouts_in_transit_minor' => $inTransit,
                'gateway_clearing_minor' => $this->ledger->systemBalance(Ledger::GATEWAY_CLEARING, $currency),
                'vat_payable_minor' => $this->ledger->systemBalance(Ledger::VAT_PAYABLE, $currency),
            ],
        ]);
    }
}
