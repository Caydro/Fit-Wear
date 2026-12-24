<?php

namespace App\Services\Money;

use App\Enums\LedgerAccountType;
use App\Models\LedgerAccount;
use App\Models\LedgerEntry;
use App\Models\LedgerTransaction;
use App\Models\User;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;
use InvalidArgumentException;

/**
 * Double-entry bookkeeping. Every money movement is one transaction whose debits equal
 * its credits; balances are always summed from entries, never edited.
 *
 * Accounts:
 * - gateway_clearing (asset): paid by buyers, not yet settled to our bank.
 * - bank (asset): settled funds; payouts leave from here.
 * - escrow (liability): held for deals until the buyer confirms.
 * - wallet:{user} (liability): what we owe a member.
 * - payouts_in_transit (liability): approved withdrawals not yet sent.
 * - vat_payable (liability): VAT collected on our fees.
 * - revenue_commission, revenue_protection, revenue_payout_fees (revenue).
 */
class Ledger
{
    public const GATEWAY_CLEARING = 'gateway_clearing';

    public const BANK = 'bank';

    public const ESCROW = 'escrow';

    public const PAYOUTS_IN_TRANSIT = 'payouts_in_transit';

    public const VAT_PAYABLE = 'vat_payable';

    public const REVENUE_COMMISSION = 'revenue_commission';

    public const REVENUE_PROTECTION = 'revenue_protection';

    public const REVENUE_PAYOUT_FEES = 'revenue_payout_fees';

    private const TYPES = [
        self::GATEWAY_CLEARING => LedgerAccountType::Asset,
        self::BANK => LedgerAccountType::Asset,
        self::ESCROW => LedgerAccountType::Liability,
        self::PAYOUTS_IN_TRANSIT => LedgerAccountType::Liability,
        self::VAT_PAYABLE => LedgerAccountType::Liability,
        self::REVENUE_COMMISSION => LedgerAccountType::Revenue,
        self::REVENUE_PROTECTION => LedgerAccountType::Revenue,
        self::REVENUE_PAYOUT_FEES => LedgerAccountType::Revenue,
    ];

    /**
     * Posts one balanced transaction. Posting the same [idempotencyKey] again returns the
     * original transaction and changes nothing.
     *
     * @param  list<array{0: string|LedgerAccount, 1: int, 2: int}>  $lines  [account, debit, credit]
     */
    public function post(string $type, string $idempotencyKey, ?Model $reference, string $currency, array $lines, ?string $description = null): LedgerTransaction
    {
        $lines = array_values(array_filter($lines, fn (array $line): bool => $line[1] > 0 || $line[2] > 0));
        $debits = array_sum(array_column($lines, 1));
        $credits = array_sum(array_column($lines, 2));

        if ($lines === [] || $debits !== $credits) {
            throw new InvalidArgumentException("Unbalanced ledger transaction [{$type}]: {$debits} != {$credits}.");
        }
        foreach ($lines as [, $debit, $credit]) {
            if ($debit < 0 || $credit < 0 || ($debit > 0 && $credit > 0)) {
                throw new InvalidArgumentException('A ledger line is either a debit or a credit, never negative.');
            }
        }

        return DB::transaction(function () use ($type, $idempotencyKey, $reference, $currency, $lines, $description): LedgerTransaction {
            $existing = LedgerTransaction::query()->where('idempotency_key', $idempotencyKey)->first();
            if ($existing !== null) {
                return $existing;
            }

            $transaction = LedgerTransaction::query()->create([
                'type' => $type,
                'idempotency_key' => $idempotencyKey,
                'reference_type' => $reference?->getMorphClass(),
                'reference_id' => $reference?->getKey(),
                'description' => $description,
            ]);

            foreach ($lines as [$account, $debit, $credit]) {
                $transaction->entries()->create([
                    'account_id' => ($account instanceof LedgerAccount ? $account : $this->system($account, $currency))->id,
                    'debit_minor' => $debit,
                    'credit_minor' => $credit,
                ]);
            }

            return $transaction;
        });
    }

    /**
     * One of our own accounts, e.g. the held money.
     */
    public function system(string $code, string $currency): LedgerAccount
    {
        $type = self::TYPES[$code] ?? throw new InvalidArgumentException("Unknown ledger account [{$code}].");

        return LedgerAccount::query()->firstOrCreate(
            ['code' => "{$code}:{$currency}"],
            ['type' => $type, 'currency' => $currency],
        );
    }

    /**
     * A member's wallet, created on first use.
     */
    public function wallet(User $user, string $currency): LedgerAccount
    {
        return LedgerAccount::query()->firstOrCreate(
            ['code' => "wallet:{$user->id}:{$currency}"],
            ['type' => LedgerAccountType::Liability, 'user_id' => $user->id, 'currency' => $currency],
        );
    }

    /**
     * Balance on the account's normal side (positive means it holds money as expected).
     */
    public function balance(LedgerAccount $account): int
    {
        $sums = LedgerEntry::query()->where('account_id', $account->id)
            ->selectRaw('COALESCE(SUM(debit_minor), 0) as debits, COALESCE(SUM(credit_minor), 0) as credits')
            ->first();
        $debits = (int) $sums->debits;
        $credits = (int) $sums->credits;

        return $account->type === LedgerAccountType::Asset ? $debits - $credits : $credits - $debits;
    }

    /**
     * How much is on one of our accounts.
     */
    public function systemBalance(string $code, string $currency): int
    {
        return $this->balance($this->system($code, $currency));
    }

    /**
     * Sum of debits minus credits over every account: zero when the books balance.
     */
    public function trialBalanceDifference(): int
    {
        $sums = LedgerEntry::query()
            ->selectRaw('COALESCE(SUM(debit_minor), 0) as debits, COALESCE(SUM(credit_minor), 0) as credits')
            ->first();

        return (int) $sums->debits - (int) $sums->credits;
    }
}
