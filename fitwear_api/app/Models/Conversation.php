<?php

namespace App\Models;

use App\Enums\MeetingPlaceStatus;
use Carbon\CarbonInterface;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Support\Str;

/**
 * One chat per item and interested member. All deals on that pair live here.
 */
#[Fillable(['item_id', 'buyer_id', 'seller_id', 'last_message_at', 'buyer_last_read_at', 'seller_last_read_at', 'contact_unlocked_at'])]
class Conversation extends Model
{
    protected static function booted(): void
    {
        static::creating(fn (Conversation $conversation) => $conversation->ulid ??= (string) Str::ulid());
    }

    public function getRouteKeyName(): string
    {
        return 'ulid';
    }

    /**
     * @return BelongsTo<Item, $this>
     */
    public function item(): BelongsTo
    {
        return $this->belongsTo(Item::class)->withTrashed();
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function buyer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'buyer_id')->withTrashed();
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function seller(): BelongsTo
    {
        return $this->belongsTo(User::class, 'seller_id')->withTrashed();
    }

    /**
     * @return HasMany<Message, $this>
     */
    public function messages(): HasMany
    {
        return $this->hasMany(Message::class);
    }

    /**
     * @return HasOne<Message, $this>
     */
    public function latestMessage(): HasOne
    {
        return $this->hasOne(Message::class)->latestOfMany();
    }

    /**
     * @return HasMany<Deal, $this>
     */
    public function deals(): HasMany
    {
        return $this->hasMany(Deal::class);
    }

    /**
     * @return HasMany<MeetingPlace, $this>
     */
    public function meetingPlaces(): HasMany
    {
        return $this->hasMany(MeetingPlace::class);
    }

    /**
     * Suggested and agreed places; at most one of each at a time.
     *
     * @return HasMany<MeetingPlace, $this>
     */
    public function openMeetingPlaces(): HasMany
    {
        return $this->meetingPlaces()->whereIn('status', [MeetingPlaceStatus::Proposed, MeetingPlaceStatus::Accepted]);
    }

    /**
     * Adds `unread_count` for [user] in the same query, so an inbox page costs one query
     * instead of one per chat.
     *
     * @param  Builder<Conversation>  $query
     */
    public function scopeWithUnreadFor(Builder $query, User $user): void
    {
        $query->select('conversations.*')->selectRaw(
            '(SELECT COUNT(*) FROM messages m WHERE m.conversation_id = conversations.id
                AND (m.sender_id IS NULL OR m.sender_id <> ?)
                AND m.created_at > COALESCE(CASE WHEN conversations.buyer_id = ? THEN conversations.buyer_last_read_at ELSE conversations.seller_last_read_at END, ?)) AS unread_count',
            [$user->id, $user->id, '1970-01-01 00:00:00'],
        );
    }

    /**
     * Whether this member is one of the two in the chat.
     */
    public function involves(?User $user): bool
    {
        return $user !== null && in_array($user->id, [$this->buyer_id, $this->seller_id], true);
    }

    /**
     * The member on the other side.
     */
    public function otherParty(User $user): User
    {
        return $user->id === $this->buyer_id ? $this->seller : $this->buyer;
    }

    /**
     * When this member last read the chat.
     */
    public function lastReadAtFor(User $user): ?CarbonInterface
    {
        return $user->id === $this->buyer_id ? $this->buyer_last_read_at : $this->seller_last_read_at;
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'last_message_at' => 'datetime',
            'buyer_last_read_at' => 'datetime',
            'seller_last_read_at' => 'datetime',
            'contact_unlocked_at' => 'datetime',
        ];
    }
}
