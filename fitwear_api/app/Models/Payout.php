<?php

namespace App\Models;

use App\Enums\PayoutMethod;
use App\Enums\PayoutStatus;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

/**
 * A withdrawal from a member's wallet. The bank details are encrypted.
 */
#[Hidden(['destination'])]
#[Fillable(['user_id', 'amount_minor', 'fee_minor', 'currency', 'method', 'destination', 'status', 'reviewed_by', 'reviewed_at', 'paid_at', 'reference', 'note'])]
class Payout extends Model
{
    protected static function booted(): void
    {
        static::creating(fn (Payout $model) => $model->ulid ??= (string) Str::ulid());
    }

    public function getRouteKeyName(): string
    {
        return 'ulid';
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }

    /**
     * What reaches the member after the payout fee.
     */
    public function netMinor(): int
    {
        return $this->amount_minor - $this->fee_minor;
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'amount_minor' => 'integer',
            'fee_minor' => 'integer',
            'method' => PayoutMethod::class,
            'status' => PayoutStatus::class,
            'destination' => 'encrypted:array',
            'reviewed_at' => 'datetime',
            'paid_at' => 'datetime',
        ];
    }
}
