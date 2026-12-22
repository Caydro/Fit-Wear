<?php

namespace App\Services\Money;

use App\Enums\InvoiceType;
use App\Models\Deal;
use App\Models\Invoice;
use App\Models\Payment;
use App\Models\User;
use Illuminate\Support\Facades\DB;

/**
 * Receipts and invoices with gap-free sequential numbers per year (FW-2026-000001).
 */
class InvoiceService
{
    /**
     * @param  list<array{label: string, amount_minor: int, vat_minor?: int}>  $lines
     */
    public function issue(InvoiceType $type, User $user, string $currency, array $lines, ?Payment $payment = null, ?Deal $deal = null): Invoice
    {
        return DB::transaction(function () use ($type, $user, $currency, $lines, $payment, $deal): Invoice {
            $year = (int) now()->format('Y');
            DB::table('invoice_sequences')->insertOrIgnore(['year' => $year, 'last_number' => 0]);
            $sequence = DB::table('invoice_sequences')->where('year', $year)->lockForUpdate()->first();
            $next = (int) $sequence->last_number + 1;
            DB::table('invoice_sequences')->where('year', $year)->update(['last_number' => $next]);

            $subtotal = array_sum(array_column($lines, 'amount_minor'));
            $vat = array_sum(array_map(fn (array $line): int => $line['vat_minor'] ?? 0, $lines));

            return Invoice::query()->create([
                'number' => sprintf('FW-%d-%06d', $year, $next),
                'type' => $type,
                'user_id' => $user->id,
                'payment_id' => $payment?->id,
                'deal_id' => $deal?->id,
                'currency' => $currency,
                'lines' => $lines,
                'subtotal_minor' => $subtotal,
                'vat_minor' => $vat,
                'total_minor' => $subtotal + $vat,
                'issued_at' => now(),
            ]);
        });
    }
}
