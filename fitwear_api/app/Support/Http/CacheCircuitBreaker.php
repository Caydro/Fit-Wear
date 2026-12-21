<?php

namespace App\Support\Http;

use Closure;
use Illuminate\Support\Facades\Cache;
use Throwable;

/**
 * Small circuit breaker for outgoing calls: after [threshold] consecutive failures the
 * service is skipped for [cooldownSeconds] and the fallback is used instead.
 */
class CacheCircuitBreaker
{
    public function __construct(
        private string $service,
        private int $threshold = 5,
        private int $cooldownSeconds = 60,
    ) {}

    /**
     * @template T
     *
     * @param  Closure(): T  $action
     * @param  Closure(): T  $fallback
     * @return T
     */
    public function call(Closure $action, Closure $fallback): mixed
    {
        if (Cache::has($this->openKey())) {
            return $fallback();
        }

        try {
            $result = $action();
            Cache::forget($this->failuresKey());

            return $result;
        } catch (Throwable $error) {
            report($error);
            $failures = (int) Cache::increment($this->failuresKey());

            if ($failures >= $this->threshold) {
                Cache::put($this->openKey(), true, $this->cooldownSeconds);
                Cache::forget($this->failuresKey());
            }

            return $fallback();
        }
    }

    private function openKey(): string
    {
        return "circuit:{$this->service}:open";
    }

    private function failuresKey(): string
    {
        return "circuit:{$this->service}:failures";
    }
}
