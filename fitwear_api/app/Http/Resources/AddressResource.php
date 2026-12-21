<?php

namespace App\Http\Resources;

use App\Models\Address;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Owner-only view of a saved place (exact coordinates).
 *
 * @mixin Address
 */
class AddressResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->ulid,
            'label' => $this->label,
            'latitude' => $this->latitude,
            'longitude' => $this->longitude,
            'area' => $this->area,
            'address_line' => $this->address_line,
            'city' => $this->whenLoaded('city', fn () => $this->city ? CityResource::make($this->city)->resolve($request) : null),
            'is_default' => $this->is_default,
        ];
    }
}
