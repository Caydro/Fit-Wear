<?php

namespace App\Http\Resources;

use App\Enums\DealStatus;
use App\Enums\MeetingPlaceStatus;
use App\Models\Conversation;
use App\Services\Chat\ChatService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * An inbox row or chat header, from the viewer's side.
 *
 * @mixin Conversation
 */
class ConversationResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $viewer = $request->user();
        $chat = app(ChatService::class);
        $isBuyer = $viewer->id === $this->buyer_id;
        $other = $isBuyer ? $this->seller : $this->buyer;
        $otherReadAt = $isBuyer ? $this->seller_last_read_at : $this->buyer_last_read_at;

        return [
            'id' => $this->ulid,
            'my_role' => $isBuyer ? 'buyer' : 'seller',
            'item' => new ItemCardResource($this->item),
            'other_party' => new UserSummaryResource($other),
            'last_message' => $this->whenLoaded('latestMessage', fn () => $this->latestMessage === null
                ? null
                : (new MessageResource($this->latestMessage->setRelation('conversation', $this->resource)))->resolve($request)),
            'unread_count' => isset($this->resource->unread_count)
                ? (int) $this->resource->unread_count
                : $chat->unreadCountFor($this->resource, $viewer),
            'other_read_at' => $otherReadAt?->toIso8601String(),
            'contact_unlocked' => $this->contact_unlocked_at !== null,
            'open_deal' => $this->openDealSummary(),
            'meeting' => [
                'pinned' => $this->meetingPlaceWith(MeetingPlaceStatus::Accepted, $request),
                'proposed' => $this->meetingPlaceWith(MeetingPlaceStatus::Proposed, $request),
            ],
            'is_blocked' => $other !== null && $viewer->isBlockedWith($other),
            'last_message_at' => $this->last_message_at?->toIso8601String(),
        ];
    }

    /**
     * @return array<string, mixed>|null
     */
    private function meetingPlaceWith(MeetingPlaceStatus $status, Request $request): ?array
    {
        $place = $this->openMeetingPlaces->firstWhere('status', $status);

        return $place === null
            ? null
            : (new MeetingPlaceResource($place->setRelation('conversation', $this->resource)))->resolve($request);
    }

    /**
     * The deal currently in play in this chat, for the banner above the messages.
     *
     * @return array{id: string, status: string, kind: string}|null
     */
    private function openDealSummary(): ?array
    {
        $deal = $this->deals()
            ->whereIn('status', DealStatus::values(DealStatus::open()))
            ->latest('id')
            ->first(['ulid', 'status', 'kind']);

        return $deal === null ? null : ['id' => $deal->ulid, 'status' => $deal->status->value, 'kind' => $deal->kind->value];
    }
}
