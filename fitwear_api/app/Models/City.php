<?php

namespace App\Models;

use App\Models\Concerns\FlushesLookupCache;
use App\Models\Concerns\HasLocalizedName;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * A city with its position, used for distances.
 */
#[Fillable(['slug', 'name_en', 'name_ar', 'governorate_en', 'governorate_ar', 'latitude', 'longitude', 'is_active', 'sort'])]
class City extends Model
{
    use FlushesLookupCache, HasLocalizedName;

    /**
     * The governorate in the current language.
     */
    public function localizedGovernorate(?string $locale = null): string
    {
        return ($locale ?? app()->getLocale()) === 'ar' ? $this->governorate_ar : $this->governorate_en;
    }

    /**
     * @param  Builder<City>  $query
     */
    public function scopeActive(Builder $query): void
    {
        $query->where('is_active', true);
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'latitude' => 'float',
            'longitude' => 'float',
            'is_active' => 'boolean',
        ];
    }
}
