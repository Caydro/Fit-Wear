<?php

namespace App\Models;

use App\Enums\PaymentStatus;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Str;

/**
 * What a buyer paid for a deal, split into item, fees and VAT.
 */
#[Hidden(['checkout_url'])]
#[Fillable(['deal_id', 'payer_id', 'payee_id', 'gateway', 'status', 'currency', 'item_minor', 'top_up_minor', 'protection_fee_minor', 'protection_vat_minor', 'total_minor', 'refunded_minor', 'gateway_reference', 'gateway_transaction_id', 'checkout_url', 'expires_at', 'paid_at', 'failed_at', 'released_at'])]
class Payment extends Model
{
    protected static function booted(): void
    {
        static::creating(fn (Payment $model) => $model->ulid ??= (string) Str::ulid());
    }

    public function getRouteKeyName(): string
    {
        return 'ulid';
    }

    /**
     * @return BelongsTo<Deal, $this>
     */
    public function deal(): BelongsTo
    {
        return $this->belongsTo(Deal::class);
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function payer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'payer_id')->withTrashed();
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function payee(): BelongsTo
    {
        return $this->belongsTo(User::class, 'payee_id')->withTrashed();
    }

    /**
     * @return HasMany<Refund, $this>
     */
    public function refunds(): HasMany
    {
        return $this->hasMany(Refund::class);
    }

    /**
     * What the payee is owed before commission: the item price plus any top-up.
     */
    public function escrowMinor(): int
    {
        return $this->item_minor + $this->top_up_minor;
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'status' => PaymentStatus::class,
            'item_minor' => 'integer',
            'top_up_minor' => 'integer',
            'protection_fee_minor' => 'integer',
            'protection_vat_minor' => 'integer',
            'total_minor' => 'integer',
            'refunded_minor' => 'integer',
            'expires_at' => 'datetime',
            'paid_at' => 'datetime',
            'failed_at' => 'datetime',
            'released_at' => 'datetime',
        ];
    }
}
