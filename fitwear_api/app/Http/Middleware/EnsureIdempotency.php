<?php

namespace App\Http\Middleware;

use App\Support\Http\ApiResponse;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Crypt;
use Symfony\Component\HttpFoundation\Response;

/**
 * Replays the first successful response for a repeated Idempotency-Key, so retries and
 * double taps never create duplicates. Usage: ->middleware('idempotent') or 'idempotent:required'.
 */
class EnsureIdempotency
{
    /**
     * Answers a repeated request from memory instead of doing it twice.
     */
    public function handle(Request $request, Closure $next, string $mode = 'optional'): Response
    {
        $key = (string) $request->header('Idempotency-Key', '');

        if ($key === '') {
            return $mode === 'required'
                ? ApiResponse::error(__('messages.idempotency.missing'), 400, code: 'idempotency_key_missing')
                : $next($request);
        }

        if (strlen($key) > 100) {
            return ApiResponse::error(__('messages.idempotency.invalid'), 400, code: 'idempotency_key_invalid');
        }

        $owner = $request->user()?->getAuthIdentifier() ?? 'guest:'.$request->ip();
        $cacheKey = 'idem:'.hash('sha256', $owner.'|'.$key);
        $fingerprint = hash('sha256', $request->method().'|'.$request->path().'|'.$request->getContent());
        $lock = Cache::lock($cacheKey.':lock', config('fitwear.idempotency.lock_seconds'));

        if (! $lock->get()) {
            return ApiResponse::error(__('messages.idempotency.in_progress'), 409, code: 'idempotency_in_progress');
        }

        try {
            $cached = Cache::get($cacheKey);

            if (is_array($cached)) {
                if ($cached['fingerprint'] !== $fingerprint) {
                    return ApiResponse::error(__('messages.idempotency.reused'), 422, code: 'idempotency_key_reused');
                }

                return response()->json(json_decode(Crypt::decryptString($cached['body']), true), $cached['status'], ['Idempotent-Replayed' => 'true']);
            }

            $response = $next($request);

            if ($response->isSuccessful()) {
                Cache::put($cacheKey, [
                    'fingerprint' => $fingerprint,
                    'status' => $response->getStatusCode(),
                    // Encrypted: the answer to a sign-up holds access tokens.
                    'body' => Crypt::encryptString((string) $response->getContent()),
                ], now()->addHours(config('fitwear.idempotency.ttl_hours')));
            }

            return $response;
        } finally {
            $lock->release();
        }
    }
}
