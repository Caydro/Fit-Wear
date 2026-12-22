<?php

namespace App\Models;

use App\Enums\MeetingPlaceStatus;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

/**
 * A spot on the map suggested in a chat. Only MeetingPlaceService changes its status.
 */
#[Fillable(['conversation_id', 'proposed_by', 'status', 'latitude', 'longitude', 'name', 'address', 'accepted_at'])]
class MeetingPlace extends Model
{
    protected static function booted(): void
    {
        static::creating(fn (MeetingPlace $place) => $place->ulid ??= (string) Str::ulid());
    }

    public function getRouteKeyName(): string
    {
        return 'ulid';
    }

    /**
     * @return BelongsTo<Conversation, $this>
     */
    public function conversation(): BelongsTo
    {
        return $this->belongsTo(Conversation::class);
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function proposer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'proposed_by')->withTrashed();
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'status' => MeetingPlaceStatus::class,
            'latitude' => 'float',
            'longitude' => 'float',
            'accepted_at' => 'datetime',
        ];
    }
}
