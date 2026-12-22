<?php

namespace App\Services\Admin;

use App\Enums\DisputeStatus;
use App\Enums\PaymentStatus;
use App\Enums\PayoutStatus;
use App\Models\Dispute;
use App\Models\LedgerEntry;
use App\Models\Payment;
use App\Models\Payout;
use App\Models\Refund;
use App\Services\Money\Ledger;
use Carbon\CarbonInterface;

/**
 * Figures for the admin dashboard and the CSV export, for a date range.
 */
class FinancialReport
{
    public function __construct(private Ledger $ledger) {}

    /**
     * @return array<string, int>
     */
    public function summary(CarbonInterface $from, CarbonInterface $to): array
    {
        $currency = (string) config('fitwear.currency.code');
        $paid = Payment::query()->whereBetween('paid_at', [$from, $to])
            ->whereIn('status', array_map(fn (PaymentStatus $s) => $s->value, [PaymentStatus::Paid, PaymentStatus::Released, PaymentStatus::PartiallyRefunded, PaymentStatus::Refunded]));

        return [
            'gmv_minor' => (int) (clone $paid)->sum('item_minor') + (int) (clone $paid)->sum('top_up_minor'),
            'payments_count' => (clone $paid)->count(),
            'revenue_commission_minor' => $this->movement(Ledger::REVENUE_COMMISSION, $currency, $from, $to),
            'revenue_protection_minor' => $this->movement(Ledger::REVENUE_PROTECTION, $currency, $from, $to),
            'revenue_payout_fees_minor' => $this->movement(Ledger::REVENUE_PAYOUT_FEES, $currency, $from, $to),
            'vat_collected_minor' => $this->movement(Ledger::VAT_PAYABLE, $currency, $from, $to),
            'refunds_minor' => (int) Refund::query()->where('status', 'succeeded')->whereBetween('created_at', [$from, $to])->sum('amount_minor'),
            'payouts_paid_minor' => (int) Payout::query()->where('status', PayoutStatus::Paid->value)->whereBetween('paid_at', [$from, $to])->sum('amount_minor'),
            'disputes_opened' => Dispute::query()->whereBetween('created_at', [$from, $to])->count(),
            // Point-in-time balances, not range figures.
            'held_now_minor' => $this->ledger->systemBalance(Ledger::ESCROW, $currency),
            'payouts_pending_minor' => (int) Payout::query()->whereIn('status', [PayoutStatus::Requested->value, PayoutStatus::Approved->value])->sum('amount_minor'),
            'disputes_open' => Dispute::query()->where('status', DisputeStatus::Open->value)->count(),
        ];
    }

    /**
     * Net credit to a revenue or liability account in the range.
     */
    private function movement(string $code, string $currency, CarbonInterface $from, CarbonInterface $to): int
    {
        $account = $this->ledger->system($code, $currency);
        $sums = LedgerEntry::query()->where('account_id', $account->id)->whereBetween('created_at', [$from, $to])
            ->selectRaw('COALESCE(SUM(credit_minor), 0) as credits, COALESCE(SUM(debit_minor), 0) as debits')->first();

        return (int) $sums->credits - (int) $sums->debits;
    }
}
