<?php

namespace App\Models;

use App\Enums\ReportReason;
use App\Enums\ReportStatus;
use App\Enums\ReportTarget;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

/**
 * A member's report about an item, a member or a message, for the moderation queue.
 */
#[Fillable(['reporter_id', 'target_type', 'target_id', 'reason', 'details', 'status', 'handled_by', 'handled_at', 'resolution'])]
class Report extends Model
{
    protected static function booted(): void
    {
        static::creating(fn (Report $report) => $report->ulid ??= (string) Str::ulid());
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function reporter(): BelongsTo
    {
        return $this->belongsTo(User::class, 'reporter_id')->withTrashed();
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function handler(): BelongsTo
    {
        return $this->belongsTo(User::class, 'handled_by');
    }

    /**
     * The reported item, member or message.
     */
    public function target(): ?Model
    {
        return match ($this->target_type) {
            ReportTarget::Item => Item::withTrashed()->find($this->target_id),
            ReportTarget::User => User::withTrashed()->find($this->target_id),
            ReportTarget::Message => Message::query()->find($this->target_id),
        };
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'target_type' => ReportTarget::class,
            'reason' => ReportReason::class,
            'status' => ReportStatus::class,
            'handled_at' => 'datetime',
        ];
    }
}
