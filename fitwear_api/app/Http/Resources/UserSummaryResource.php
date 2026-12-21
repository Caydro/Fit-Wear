<?php

namespace App\Http\Resources;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * What any member may see about another member. Never phone, email or exact location.
 *
 * @mixin User
 */
class UserSummaryResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $profile = $this->profile;

        return [
            'id' => $this->ulid,
            'name' => $this->name,
            'avatar_url' => $this->avatarUrl(),
            'city' => $profile?->city?->localizedName(),
            'is_phone_verified' => $this->phone_verified_at !== null,
            'is_id_verified' => $this->id_verified_at !== null,
            'rating_avg' => $profile?->rating_avg ?? 0.0,
            'rating_count' => $profile?->rating_count ?? 0,
            'completed_deals_count' => $profile?->completed_deals_count ?? 0,
            'response_time_minutes' => $profile?->response_time_minutes,
            'member_since' => $this->created_at?->toIso8601String(),
        ];
    }
}
