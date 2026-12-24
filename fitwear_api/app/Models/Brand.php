<?php

namespace App\Models;

use App\Models\Concerns\FlushesLookupCache;
use Database\Factories\BrandFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

/**
 * A clothing brand. Members' own suggestions wait for approval.
 */
#[Fillable(['slug', 'name', 'name_ar', 'is_local', 'is_approved'])]
class Brand extends Model
{
    /** @use HasFactory<BrandFactory> */
    use FlushesLookupCache, HasFactory;

    /**
     * The name in the current language.
     */
    public function localizedName(?string $locale = null): string
    {
        return ($locale ?? app()->getLocale()) === 'ar' && $this->name_ar ? $this->name_ar : $this->name;
    }

    /**
     * @param  Builder<Brand>  $query
     */
    public function scopeApproved(Builder $query): void
    {
        $query->where('is_approved', true);
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'is_local' => 'boolean',
            'is_approved' => 'boolean',
        ];
    }
}
