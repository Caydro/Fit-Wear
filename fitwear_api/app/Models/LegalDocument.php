<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * One version of a legal text. New versions are added, old ones stay.
 */
#[Fillable(['slug', 'locale', 'version', 'title', 'body', 'published_at'])]
class LegalDocument extends Model
{
    /**
     * The newest published version of a document in a language.
     */
    public static function latestPublished(string $slug, string $locale): ?self
    {
        return self::query()
            ->where('slug', $slug)
            ->where('locale', $locale)
            ->whereNotNull('published_at')
            ->where('published_at', '<=', now())
            ->orderByDesc('version')
            ->first();
    }

    /**
     * @param  Builder<LegalDocument>  $query
     */
    public function scopePublished(Builder $query): void
    {
        $query->whereNotNull('published_at')->where('published_at', '<=', now());
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'version' => 'integer',
            'published_at' => 'datetime',
        ];
    }
}
