<?php

namespace App\Services\Auth;

use App\Enums\OtpPurpose;
use App\Models\OtpChallenge;
use App\Support\Sms\SmsProvider;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * One-time codes sent by SMS. Codes are stored only as an HMAC, expire quickly, allow a few
 * attempts, and have a resend cooldown plus a per-window send limit per phone number.
 */
class OtpService
{
    public function __construct(private SmsProvider $sms) {}

    /**
     * @return array{expires_in: int, resend_in: int}
     *
     * @throws ThrottleRequestsException
     */
    public function send(string $phoneE164, OtpPurpose $purpose, ?string $ip = null): array
    {
        $config = config('fitwear.otp');
        $latest = OtpChallenge::query()
            ->where('phone_e164', $phoneE164)
            ->where('purpose', $purpose->value)
            ->latest('id')
            ->first();

        if ($latest !== null) {
            $nextAllowedAt = $latest->created_at->copy()->addSeconds($config['resend_cooldown_seconds']);

            if ($nextAllowedAt->isFuture()) {
                throw $this->throttled((int) ceil(now()->diffInSeconds($nextAllowedAt)));
            }
        }

        $windowStart = now()->subMinutes($config['send_window_minutes']);
        $sentInWindow = OtpChallenge::query()
            ->where('phone_e164', $phoneE164)
            ->where('purpose', $purpose->value)
            ->where('created_at', '>=', $windowStart)
            ->orderBy('id')
            ->get(['id', 'created_at']);

        if ($sentInWindow->count() >= $config['max_sends_per_phone_per_window']) {
            $retryAt = $sentInWindow->first()->created_at->copy()->addMinutes($config['send_window_minutes']);

            throw $this->throttled((int) max(1, ceil(now()->diffInSeconds($retryAt))));
        }

        $code = $this->generateCode($config['length']);

        DB::transaction(function () use ($phoneE164, $purpose, $code, $ip, $config): void {
            OtpChallenge::query()
                ->where('phone_e164', $phoneE164)
                ->where('purpose', $purpose->value)
                ->whereNull('consumed_at')
                ->update(['consumed_at' => now()]);

            OtpChallenge::query()->create([
                'phone_e164' => $phoneE164,
                'purpose' => $purpose->value,
                'code_hash' => $this->hash($phoneE164, $code),
                'expires_at' => now()->addSeconds($config['ttl_seconds']),
                'ip' => $ip,
            ]);
        });

        $this->sms->send($phoneE164, __('messages.otp.sms', [
            'code' => $code,
            'minutes' => (int) ceil($config['ttl_seconds'] / 60),
        ]));

        return [
            'expires_in' => $config['ttl_seconds'],
            'resend_in' => $config['resend_cooldown_seconds'],
        ];
    }

    /**
     * Consumes the open challenge when the code matches.
     *
     * @throws ValidationException
     */
    public function verify(string $phoneE164, OtpPurpose $purpose, string $code): void
    {
        $maxAttempts = config('fitwear.otp.max_attempts');

        $result = DB::transaction(function () use ($phoneE164, $purpose, $code, $maxAttempts): string {
            $challenge = OtpChallenge::query()
                ->where('phone_e164', $phoneE164)
                ->where('purpose', $purpose->value)
                ->whereNull('consumed_at')
                ->latest('id')
                ->lockForUpdate()
                ->first();

            if ($challenge === null || ! $challenge->isOpen()) {
                return 'expired';
            }

            if (! hash_equals($challenge->code_hash, $this->hash($phoneE164, $code))) {
                $challenge->attempts++;

                if ($challenge->attempts >= $maxAttempts) {
                    $challenge->consumed_at = now();
                }

                $challenge->save();

                return $challenge->consumed_at !== null ? 'locked' : 'mismatch';
            }

            $challenge->forceFill(['consumed_at' => now()])->save();

            return 'ok';
        });

        // Thrown outside the transaction so the attempt counter is committed.
        match ($result) {
            'ok' => null,
            'mismatch' => throw ValidationException::withMessages(['code' => __('messages.otp.invalid')]),
            'locked' => throw ValidationException::withMessages(['code' => __('messages.otp.too_many_attempts')]),
            default => throw ValidationException::withMessages(['code' => __('messages.otp.expired')]),
        };
    }

    private function generateCode(int $length): string
    {
        return str_pad((string) random_int(0, (10 ** $length) - 1), $length, '0', STR_PAD_LEFT);
    }

    private function hash(string $phoneE164, string $code): string
    {
        return hash_hmac('sha256', $phoneE164.'|'.$code, (string) config('app.key'));
    }

    private function throttled(int $retryAfterSeconds): ThrottleRequestsException
    {
        return new ThrottleRequestsException(
            __('messages.otp.wait', ['seconds' => $retryAfterSeconds]),
            null,
            ['Retry-After' => $retryAfterSeconds],
        );
    }
}
