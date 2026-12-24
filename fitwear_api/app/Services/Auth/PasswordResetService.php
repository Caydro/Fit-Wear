<?php

namespace App\Services\Auth;

use App\Models\User;
use App\Notifications\PasswordResetCode;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Validation\ValidationException;

/**
 * Password reset with a 6-digit code sent by email (works inside the app; no web link).
 * The answer to "forgot" is the same whether or not the email exists.
 */
class PasswordResetService
{
    public const CODE_TTL_MINUTES = 15;

    private const MAX_ATTEMPTS = 5;

    public function __construct(private TokenService $tokens) {}

    /**
     * Emails a code, or quietly does nothing when there is no such account.
     */
    public function sendCode(string $email): void
    {
        $user = User::query()->where('email', $email)->first();

        if ($user === null || $user->password === null && $user->email_verified_at === null) {
            return;
        }

        $code = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        DB::table('password_reset_tokens')->updateOrInsert(
            ['email' => $email],
            ['token' => $this->hash($email, $code), 'created_at' => now()],
        );
        RateLimiter::clear($this->attemptsKey($email));

        $user->notify(new PasswordResetCode($code, self::CODE_TTL_MINUTES));
    }

    /**
     * Sets the new password, signs out every device, and returns fresh tokens for this one.
     *
     * @throws ValidationException
     */
    public function reset(string $email, string $code, string $password, ?string $deviceName, ?string $ip): array
    {
        $key = $this->attemptsKey($email);

        if (RateLimiter::tooManyAttempts($key, self::MAX_ATTEMPTS)) {
            throw ValidationException::withMessages(['code' => __('messages.otp.too_many_attempts')]);
        }

        $row = DB::table('password_reset_tokens')->where('email', $email)->first();
        $user = User::query()->where('email', $email)->first();
        $valid = $row !== null
            && $user !== null
            && now()->subMinutes(self::CODE_TTL_MINUTES)->lessThanOrEqualTo($row->created_at)
            && hash_equals($row->token, $this->hash($email, $code));

        if (! $valid) {
            RateLimiter::hit($key, self::CODE_TTL_MINUTES * 60);

            throw ValidationException::withMessages(['code' => __('messages.otp.invalid')]);
        }

        return DB::transaction(function () use ($user, $email, $password, $deviceName, $ip, $key): array {
            $user->forceFill(['password' => $password, 'email_verified_at' => $user->email_verified_at ?? now()])->save();
            DB::table('password_reset_tokens')->where('email', $email)->delete();
            RateLimiter::clear($key);
            $this->tokens->revokeAll($user);

            return ['user' => $user, 'tokens' => $this->tokens->issue($user, $deviceName, $ip)];
        });
    }

    private function hash(string $email, string $code): string
    {
        return hash_hmac('sha256', $email.'|'.$code, (string) config('app.key'));
    }

    private function attemptsKey(string $email): string
    {
        return 'password-reset-attempts:'.sha1($email);
    }
}
