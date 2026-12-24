<?php

namespace App\Services\Auth;

use App\Models\RefreshToken;
use App\Models\User;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Laravel\Sanctum\PersonalAccessToken;

/**
 * Issues short-lived Sanctum access tokens paired with rotating refresh tokens.
 *
 * Every login starts a token "family". Each refresh replaces the refresh token and the access
 * token of that family. Presenting an already-used refresh token means it was copied, so the
 * whole family is revoked (reuse detection).
 */
class TokenService
{
    /**
     * A new pair of tokens for one device.
     */
    public function issue(User $user, ?string $deviceName = null, ?string $ip = null, ?string $family = null): IssuedTokens
    {
        $family ??= (string) Str::uuid();
        $accessExpiresAt = now()->toImmutable()->addMinutes(config('fitwear.auth.access_token_ttl_minutes'));
        $refreshExpiresAt = now()->toImmutable()->addDays(config('fitwear.auth.refresh_token_ttl_days'));

        $newAccessToken = $user->createToken($deviceName ?: 'mobile', ['*'], $accessExpiresAt);
        $newAccessToken->accessToken->forceFill(['refresh_family' => $family])->save();

        $plainRefreshToken = Str::random(64);

        RefreshToken::query()->create([
            'user_id' => $user->id,
            'family' => $family,
            'token_hash' => self::hash($plainRefreshToken),
            'device_name' => $deviceName,
            'created_ip' => $ip,
            'expires_at' => $refreshExpiresAt,
        ]);

        return new IssuedTokens($newAccessToken->plainTextToken, $accessExpiresAt, $plainRefreshToken, $refreshExpiresAt);
    }

    /**
     * @throws AuthenticationException when the token is unknown, expired, reused or the user may not sign in.
     */
    public function refresh(string $plainRefreshToken, ?string $ip = null): IssuedTokens
    {
        $outcome = DB::transaction(function () use ($plainRefreshToken, $ip): IssuedTokens|string {
            $current = RefreshToken::query()
                ->where('token_hash', self::hash($plainRefreshToken))
                ->lockForUpdate()
                ->first();

            if ($current === null) {
                return 'unknown';
            }

            if ($current->revoked_at !== null) {
                $this->revokeFamily($current->family);

                return 'reused';
            }

            $user = $current->user;

            if ($current->expires_at->isPast() || $user === null || ! $user->status->canAuthenticate()) {
                $this->revokeFamily($current->family);

                return 'expired';
            }

            PersonalAccessToken::query()->where('refresh_family', $current->family)->delete();

            $tokens = $this->issue($user, $current->device_name, $ip, $current->family);

            $current->forceFill([
                'revoked_at' => now(),
                'replaced_by_id' => RefreshToken::query()->where('token_hash', self::hash($tokens->refreshToken))->value('id'),
            ])->save();

            return $tokens;
        });

        if (! $outcome instanceof IssuedTokens) {
            // Thrown after the transaction so a reuse-detected revocation is committed, not rolled back.
            throw new AuthenticationException(__('messages.auth.refresh_invalid'));
        }

        return $outcome;
    }

    /**
     * Signs out one device.
     */
    public function revokeFamily(string $family): void
    {
        RefreshToken::query()->where('family', $family)->whereNull('revoked_at')->update(['revoked_at' => now()]);
        PersonalAccessToken::query()->where('refresh_family', $family)->delete();
    }

    /**
     * Signs out every device.
     */
    public function revokeAll(User $user): void
    {
        $user->refreshTokens()->whereNull('revoked_at')->update(['revoked_at' => now()]);
        $user->tokens()->delete();
    }

    private static function hash(string $plain): string
    {
        return hash('sha256', $plain);
    }
}
