<?php

namespace App\Support\Lookups;

use Closure;
use Illuminate\Contracts\Cache\Repository;

/**
 * Caches lookup responses per locale. Flushing bumps a version number instead of
 * deleting keys, so it works on every cache store (tags are not available everywhere).
 */
class LookupCache
{
    private const VERSION_KEY = 'lookups:version';

    public function __construct(private Repository $cache) {}

    /**
     * @template T
     *
     * @param  Closure(): T  $callback
     * @return T
     */
    public function remember(string $key, Closure $callback): mixed
    {
        $version = (int) $this->cache->get(self::VERSION_KEY, 1);
        $fullKey = sprintf('lookups:v%d:%s:%s', $version, app()->getLocale(), $key);

        return $this->cache->remember($fullKey, config('fitwear.lookups.cache_ttl_seconds'), $callback);
    }

    /**
     * Forgets all saved lists.
     */
    public function flush(): void
    {
        $version = (int) $this->cache->get(self::VERSION_KEY, 1);
        $this->cache->forever(self::VERSION_KEY, $version + 1);
    }
}
