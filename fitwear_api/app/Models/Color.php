<?php

namespace App\Models;

use App\Models\Concerns\FlushesLookupCache;
use App\Models\Concerns\HasLocalizedName;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * A colour with its shade.
 */
#[Fillable(['slug', 'name_en', 'name_ar', 'hex', 'is_active', 'sort'])]
class Color extends Model
{
    use FlushesLookupCache, HasLocalizedName;

    /**
     * @param  Builder<Color>  $query
     */
    public function scopeActive(Builder $query): void
    {
        $query->where('is_active', true)->orderBy('sort')->orderBy('id');
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'is_active' => 'boolean',
        ];
    }
}
