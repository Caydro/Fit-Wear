<?php

namespace App\Http\Resources;

use App\Models\UserSize;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin UserSize
 */
class UserSizeResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'size_value_id' => $this->size_value_id,
            'size_system' => $this->sizeValue->sizeSystem->code,
            'value' => $this->sizeValue->value,
            'label' => $this->sizeValue->localizedLabel(),
            'audience' => $this->audience->value,
        ];
    }
}
