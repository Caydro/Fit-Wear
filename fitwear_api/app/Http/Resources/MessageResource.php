<?php

namespace App\Http\Resources;

use App\Enums\MessageType;
use App\Models\Message;
use App\Services\Chat\ChatService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * The same for both members (it is also broadcast); the app compares sender_id with its own id.
 *
 * @mixin Message
 */
class MessageResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $conversation = $this->conversation;
        $isDeal = $this->type === MessageType::Deal;
        $isMeeting = $this->type === MessageType::Meeting;
        $photo = $this->type === MessageType::Photo ? $this->getFirstMedia('photo') : null;

        return [
            'id' => $this->ulid,
            'conversation_id' => $conversation->ulid,
            'type' => $this->type->value,
            'sender_id' => $this->sender?->ulid,
            'body' => $isDeal || $isMeeting ? null : app(ChatService::class)->visibleBody($conversation, $this->body),
            'photo' => $photo === null ? null : [
                'thumb_url' => $photo->getUrl('thumb'),
                'medium_url' => $photo->getUrl('medium'),
            ],
            'deal' => $isDeal ? [
                'id' => $this->deal?->ulid,
                ...((array) json_decode((string) $this->body, true)),
            ] : null,
            'meeting' => $isMeeting ? [
                'event' => $this->body,
                'place' => $this->meetingPlace === null
                    ? null
                    : (new MeetingPlaceResource($this->meetingPlace->setRelation('conversation', $conversation)))->resolve($request),
            ] : null,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
