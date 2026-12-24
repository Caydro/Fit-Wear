<?php

namespace App\Models;

use App\Enums\Audience;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * A size a member wears.
 */
#[Fillable(['user_id', 'size_value_id', 'audience'])]
class UserSize extends Model
{
    /**
     * @return BelongsTo<SizeValue, $this>
     */
    public function sizeValue(): BelongsTo
    {
        return $this->belongsTo(SizeValue::class);
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'audience' => Audience::class,
        ];
    }
}
