<?php

namespace App\Models;

use App\Models\Concerns\FlushesLookupCache;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * One size in a system.
 */
#[Fillable(['size_system_id', 'value', 'label_en', 'label_ar', 'conversions', 'sort'])]
class SizeValue extends Model
{
    use FlushesLookupCache;

    /**
     * @return BelongsTo<SizeSystem, $this>
     */
    public function sizeSystem(): BelongsTo
    {
        return $this->belongsTo(SizeSystem::class);
    }

    /**
     * The size in the current language.
     */
    public function localizedLabel(?string $locale = null): string
    {
        return ($locale ?? app()->getLocale()) === 'ar' ? $this->label_ar : $this->label_en;
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'conversions' => 'array',
        ];
    }
}
