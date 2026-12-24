<?php

namespace App\Support\Push;

use Illuminate\Support\Facades\Log;

/**
 * Development driver: records that a push would be sent, without tokens or message text.
 */
class LogPushSender implements PushSender
{
    /**
     * Writes the notification to the log instead of sending it.
     */
    public function send(array $tokens, PushMessage $message): array
    {
        Log::info('Push (log driver)', ['devices' => count($tokens), 'type' => $message->data['type'] ?? null]);

        return [];
    }
}
