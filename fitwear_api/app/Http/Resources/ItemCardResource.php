<?php

namespace App\Http\Resources;

use App\Models\Item;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Compact listing for grids and lists.
 *
 * @mixin Item
 */
class ItemCardResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $cover = $this->getFirstMedia('photos');

        return [
            'id' => $this->ulid,
            'status' => $this->status->value,
            'title' => $this->title,
            'cover_url' => $cover?->getUrl('thumb'),
            'deal_type' => $this->deal_type?->value,
            'price' => $this->price_minor === null ? null : ['amount_minor' => $this->price_minor, 'currency' => $this->currency],
            'size_label' => $this->sizeValue?->localizedLabel(),
            'area' => $this->area,
            'city' => $this->city?->localizedName(),
            'published_at' => $this->published_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
