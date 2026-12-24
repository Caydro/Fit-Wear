<?php

namespace App\Support\Sms;

use Illuminate\Support\Facades\Log;

/**
 * Development provider: writes the message to the log instead of sending it.
 * Never bound in production (see AppServiceProvider).
 */
class LogSmsProvider implements SmsProvider
{
    /**
     * Writes the SMS to the log instead of sending it. Refused in production.
     */
    public function send(string $phoneE164, string $message): void
    {
        Log::channel(config('logging.default'))->info('SMS (log driver)', [
            'to' => $phoneE164,
            'message' => $message,
        ]);
    }
}
