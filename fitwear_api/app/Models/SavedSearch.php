<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

/**
 * A search a member saved, with optional alerts for new matching items.
 * [filters] holds the same keys GET /items accepts.
 */
#[Fillable(['name', 'filters', 'alert_enabled'])]
class SavedSearch extends Model
{
    public const MAX_PER_USER = 20;

    protected static function booted(): void
    {
        static::creating(function (SavedSearch $search): void {
            $search->ulid ??= (string) Str::ulid();
            $search->last_checked_at ??= now();
        });
    }

    public function getRouteKeyName(): string
    {
        return 'ulid';
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'filters' => 'array',
            'alert_enabled' => 'boolean',
            'last_checked_at' => 'datetime',
        ];
    }
}
