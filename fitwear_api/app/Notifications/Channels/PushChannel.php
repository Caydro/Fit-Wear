<?php

namespace App\Notifications\Channels;

use App\Models\DeviceToken;
use App\Models\User;
use App\Support\Push\PushMessage;
use App\Support\Push\PushSender;
use Illuminate\Notifications\Notification;

/**
 * Delivers notifications that implement toPush() to the member's phones and forgets dead tokens.
 */
class PushChannel
{
    public function __construct(private PushSender $sender) {}

    /**
     * Sends to every phone of the member.
     */
    public function send(object $notifiable, Notification $notification): void
    {
        if (! $notifiable instanceof User || ! method_exists($notification, 'toPush')) {
            return;
        }

        $tokens = $notifiable->routeNotificationForPush();
        if ($tokens === []) {
            return;
        }

        /** @var PushMessage $message */
        $message = $notification->toPush($notifiable);
        $invalid = $this->sender->send($tokens, $message);

        if ($invalid !== []) {
            DeviceToken::query()->whereIn('token_hash', array_map(fn (string $t): string => hash('sha256', $t), $invalid))->delete();
        }
    }
}
