<?php

namespace App\Models\Concerns;

use App\Support\Lookups\LookupCache;

/**
 * Any change to a lookup row (category, brand, size...) invalidates the cached lookup responses.
 */
trait FlushesLookupCache
{
    /**
     * Any change clears the saved lists, so the app sees it at once.
     */
    protected static function bootFlushesLookupCache(): void
    {
        static::saved(fn () => app(LookupCache::class)->flush());
        static::deleted(fn () => app(LookupCache::class)->flush());
    }
}
