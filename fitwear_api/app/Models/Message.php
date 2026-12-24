<?php

namespace App\Models;

use App\Enums\MessageType;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;
use Spatie\Image\Enums\Fit;
use Spatie\MediaLibrary\HasMedia;
use Spatie\MediaLibrary\InteractsWithMedia;
use Spatie\MediaLibrary\MediaCollections\Models\Media;

/**
 * One entry in a chat: text, photo, deal or meeting place.
 */
#[Fillable(['conversation_id', 'sender_id', 'type', 'body', 'deal_id', 'meeting_place_id'])]
class Message extends Model implements HasMedia
{
    use InteractsWithMedia;

    public const UPDATED_AT = null;

    protected static function booted(): void
    {
        static::creating(fn (Message $message) => $message->ulid ??= (string) Str::ulid());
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
    public function sender(): BelongsTo
    {
        return $this->belongsTo(User::class, 'sender_id')->withTrashed();
    }

    /**
     * @return BelongsTo<Deal, $this>
     */
    public function deal(): BelongsTo
    {
        return $this->belongsTo(Deal::class);
    }

    /**
     * @return BelongsTo<MeetingPlace, $this>
     */
    public function meetingPlace(): BelongsTo
    {
        return $this->belongsTo(MeetingPlace::class);
    }

    /**
     * One photo per message.
     */
    public function registerMediaCollections(): void
    {
        $this->addMediaCollection('photo')->singleFile();
    }

    /**
     * Smaller copies for the chat and for full screen.
     */
    public function registerMediaConversions(?Media $media = null): void
    {
        $this->addMediaConversion('medium')->fit(Fit::Max, 1200, 1200)->format('webp')->nonQueued();
        $this->addMediaConversion('thumb')->fit(Fit::Max, 400, 400)->format('webp')->nonQueued();
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'type' => MessageType::class,
            'created_at' => 'datetime',
        ];
    }
}
