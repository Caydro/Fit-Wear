<?php

namespace App\Models;

use App\Enums\DisputeReason;
use App\Enums\DisputeStatus;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

/**
 * A problem the buyer reported on a paid deal.
 */
#[Fillable(['deal_id', 'opened_by', 'reason', 'details', 'status', 'previous_deal_status', 'resolution_note', 'refund_minor', 'resolved_by', 'resolved_at'])]
class Dispute extends Model
{
    protected static function booted(): void
    {
        static::creating(fn (Dispute $model) => $model->ulid ??= (string) Str::ulid());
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
    public function opener(): BelongsTo
    {
        return $this->belongsTo(User::class, 'opened_by')->withTrashed();
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'reason' => DisputeReason::class,
            'status' => DisputeStatus::class,
            'refund_minor' => 'integer',
            'resolved_at' => 'datetime',
        ];
    }
}
