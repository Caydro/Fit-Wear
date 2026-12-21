<?php

namespace App\Models;

use App\Enums\FeeKey;
use App\Models\Concerns\FlushesLookupCache;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

/**
 * One versioned fee value. Never update a row: insert a new one with a later effective_from.
 */
#[Fillable(['key', 'value', 'effective_from', 'created_by'])]
class FeeSetting extends Model
{
    use FlushesLookupCache;

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'key' => FeeKey::class,
            'value' => 'integer',
            'effective_from' => 'datetime',
        ];
    }
}
