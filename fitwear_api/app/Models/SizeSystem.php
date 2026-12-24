<?php

namespace App\Models;

use App\Models\Concerns\FlushesLookupCache;
use App\Models\Concerns\HasLocalizedName;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * A way of sizing, e.g. letters or EU numbers.
 */
#[Fillable(['code', 'name_en', 'name_ar', 'sort'])]
class SizeSystem extends Model
{
    use FlushesLookupCache, HasLocalizedName;

    /**
     * @return HasMany<SizeValue, $this>
     */
    public function values(): HasMany
    {
        return $this->hasMany(SizeValue::class)->orderBy('sort')->orderBy('id');
    }
}
