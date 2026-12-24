<?php

namespace App\Models;

use App\Models\Concerns\FlushesLookupCache;
use App\Models\Concerns\HasLocalizedName;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * What clothes are made of.
 */
#[Fillable(['slug', 'name_en', 'name_ar', 'is_active', 'sort'])]
class Material extends Model
{
    use FlushesLookupCache, HasLocalizedName;

    /**
     * @param  Builder<Material>  $query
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
