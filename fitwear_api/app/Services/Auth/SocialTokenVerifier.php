<?php

namespace App\Services\Auth;

use App\Enums\SocialProvider;
use Firebase\JWT\JWK;
use Firebase\JWT\JWT;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Throwable;

/**
 * Verifies Google and Apple ID tokens locally: signature against the provider's published
 * keys (cached), issuer, audience (our client IDs), expiry and, for Apple, the nonce.
 */
class SocialTokenVerifier
{
    private const KEYS_CACHE_SECONDS = 6 * 3600;

    private const CLOCK_LEEWAY_SECONDS = 60;

    /**
     * @throws AuthenticationException
     */
    public function verify(SocialProvider $provider, string $idToken, ?string $rawNonce = null): SocialIdentity
    {
        $config = config('services.'.$provider->value);

        if (($config['client_ids'] ?? []) === []) {
            throw new AuthenticationException(__('messages.auth.social_unavailable'));
        }

        try {
            JWT::$leeway = self::CLOCK_LEEWAY_SECONDS;
            $claims = (array) JWT::decode($idToken, JWK::parseKeySet($this->keys($provider, $config['jwks_url'])));
        } catch (Throwable) {
            throw new AuthenticationException(__('messages.auth.social_invalid'));
        }

        $audiences = (array) ($claims['aud'] ?? []);
        $validAudience = array_intersect($audiences, $config['client_ids']) !== [];
        $validIssuer = in_array($claims['iss'] ?? null, $config['issuers'], true);
        $validNonce = $rawNonce === null || hash_equals((string) ($claims['nonce'] ?? ''), hash('sha256', $rawNonce));

        if (! $validAudience || ! $validIssuer || ! $validNonce || empty($claims['sub'])) {
            throw new AuthenticationException(__('messages.auth.social_invalid'));
        }

        $emailVerified = filter_var($claims['email_verified'] ?? false, FILTER_VALIDATE_BOOLEAN);

        return new SocialIdentity(
            provider: $provider,
            providerUserId: (string) $claims['sub'],
            email: isset($claims['email']) ? mb_strtolower((string) $claims['email']) : null,
            emailVerified: $emailVerified,
        );
    }

    /**
     * @return array<string, mixed>
     */
    private function keys(SocialProvider $provider, string $url): array
    {
        return Cache::remember('social-jwks:'.$provider->value, self::KEYS_CACHE_SECONDS, function () use ($url): array {
            return Http::connectTimeout(5)->timeout(10)->retry(2, 200, throw: false)->get($url)->throw()->json();
        });
    }
}
