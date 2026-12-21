<?php

namespace App\Http\Resources;

use App\Models\SizeSystem;
use App\Models\SizeValue;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin SizeSystem
 */
class SizeSystemResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'code' => $this->code,
            'name' => $this->localizedName(),
            'values' => $this->whenLoaded('values', fn () => $this->values->map(fn (SizeValue $value): array => [
                'id' => $value->id,
                'value' => $value->value,
                'label' => $value->localizedLabel(),
                'conversions' => $value->conversions,
            ])->values()),
        ];
    }
}
