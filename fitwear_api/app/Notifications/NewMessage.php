<?php

namespace App\Notifications;

use App\Models\Message;
use App\Models\User;
use App\Notifications\Channels\PushChannel;
use App\Support\Push\PushMessage;
use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Notification;

/**
 * Push only: the chat itself is the record, so messages don't fill the notification centre.
 */
class NewMessage extends Notification
{
    use Queueable;

    private const PREVIEW_LENGTH = 80;

    public function __construct(public Message $message, public string $preview) {}

    /**
     * @return list<string>
     */
    public function via(object $notifiable): array
    {
        return [PushChannel::class];
    }

    /**
     * The sender's name and the start of the message. Hidden contact details stay hidden.
     */
    public function toPush(User $notifiable): PushMessage
    {
        $locale = $notifiable->locale ?? config('app.locale');
        $sender = $this->message->sender?->name ?? __('messages.push.someone', [], $locale);

        return new PushMessage(
            $sender,
            mb_strimwidth($this->preview, 0, self::PREVIEW_LENGTH, '...'),
            ['type' => 'message', 'conversation_id' => $this->message->conversation->ulid],
        );
    }
}
