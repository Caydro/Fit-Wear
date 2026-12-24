<?php

namespace App\Models;

use App\Enums\TagGroup;
use App\Models\Concerns\FlushesLookupCache;
use App\Models\Concerns\HasLocalizedName;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * A word that describes style or season.
 */
#[Fillable(['slug', 'group', 'name_en', 'name_ar', 'is_active', 'sort'])]
class Tag extends Model
{
    use FlushesLookupCache, HasLocalizedName;

    /**
     * @param  Builder<Tag>  $query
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
            'group' => TagGroup::class,
            'is_active' => 'boolean',
        ];
    }
}
