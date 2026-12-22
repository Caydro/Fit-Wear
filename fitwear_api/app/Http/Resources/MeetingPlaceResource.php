<?php

namespace App\Http\Resources;

use App\Models\MeetingPlace;
use App\Services\Chat\ChatService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * The same for both members (it is also broadcast inside messages).
 *
 * @mixin MeetingPlace
 */
class MeetingPlaceResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->ulid,
            'status' => $this->status->value,
            'proposed_by' => $this->proposer?->ulid,
            'latitude' => $this->latitude,
            'longitude' => $this->longitude,
            // The name comes from a member, so it follows the same contact rules as chat text.
            'name' => app(ChatService::class)->visibleBody($this->conversation, $this->name),
            'address' => $this->address,
        ];
    }
}
