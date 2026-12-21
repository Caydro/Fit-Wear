<?php

namespace App\Http\Resources;

use App\Models\User;
use App\Services\Legal\ConsentService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * The signed-in user's own account. Never use this for other users: it contains the phone number.
 *
 * @mixin User
 */
class MeResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $this->resource->loadMissing(['profile.city', 'socialAccounts', 'media']);
        $profile = $this->profile;
        $hasAcceptedTerms = app(ConsentService::class)->hasAcceptedRequired($this->resource);

        return [
            'id' => $this->ulid,
            'name' => $this->name,
            'email' => $this->email,
            'phone' => $this->phone_e164,
            'avatar_url' => $this->avatarUrl(),
            'bio' => $profile?->bio,
            'city' => $profile?->city ? CityResource::make($profile->city)->resolve($request) : null,
            'is_phone_verified' => $this->phone_verified_at !== null,
            'is_email_verified' => $this->email_verified_at !== null,
            'is_id_verified' => $this->id_verified_at !== null,
            'has_password' => $this->password !== null,
            'linked_providers' => $this->socialAccounts->pluck('provider')->map->value->values(),
            'has_accepted_terms' => $hasAcceptedTerms,
            // The app sends members to "complete profile" until this is true.
            'is_profile_complete' => $this->name !== null && $hasAcceptedTerms,
            'locale' => $this->locale,
            'status' => $this->status->value,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
