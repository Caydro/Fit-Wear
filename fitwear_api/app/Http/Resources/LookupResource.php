<?php

namespace App\Http\Resources;

use App\Models\Material;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Shared shape for simple lookups (materials, tags).
 *
 * @mixin Material
 */
class LookupResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return array_filter([
            'id' => $this->id,
            'slug' => $this->slug,
            'name' => $this->localizedName(),
            'group' => $this->resource->getAttribute('group')?->value,
        ], fn (mixed $value): bool => $value !== null);
    }
}
