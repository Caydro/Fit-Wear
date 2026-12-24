<?php

namespace App\Services\Auth;

use Carbon\CarbonImmutable;

/**
 * A fresh pair of tokens. The only moment they exist in readable form.
 */
final readonly class IssuedTokens
{
    public function __construct(
        public string $accessToken,
        public CarbonImmutable $accessTokenExpiresAt,
        public string $refreshToken,
        public CarbonImmutable $refreshTokenExpiresAt,
    ) {}

    /**
     * @return array{token_type: string, access_token: string, expires_in: int, expires_at: string, refresh_token: string, refresh_expires_at: string}
     */
    public function toArray(): array
    {
        return [
            'token_type' => 'Bearer',
            'access_token' => $this->accessToken,
            'expires_in' => (int) max(0, now()->diffInSeconds($this->accessTokenExpiresAt)),
            'expires_at' => $this->accessTokenExpiresAt->toIso8601String(),
            'refresh_token' => $this->refreshToken,
            'refresh_expires_at' => $this->refreshTokenExpiresAt->toIso8601String(),
        ];
    }
}
