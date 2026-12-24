<?php

namespace App\Notifications;

use App\Models\Deal;
use App\Models\User;
use App\Notifications\Channels\PushChannel;
use App\Support\Push\PushMessage;
use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Notification;

/**
 * Something happened on a deal: new offer, counter, accepted, declined, cancelled,
 * arranged, shipped, received, completed (with a rating request) or expired.
 */
class DealActivity extends Notification
{
    use Queueable;

    public const TYPES = [
        'offer_received', 'countered', 'accepted', 'declined', 'cancelled',
        'scheduled', 'shipped', 'received', 'completed', 'expired', 'unavailable',
    ];

    public function __construct(public Deal $deal, public string $type, public ?string $actorName = null) {}

    /**
     * @return list<string>
     */
    public function via(object $notifiable): array
    {
        return ['database', PushChannel::class];
    }

    /**
     * @return array<string, mixed>
     */
    public function toArray(object $notifiable): array
    {
        return [
            'type' => 'deal_'.$this->type,
            'deal_id' => $this->deal->ulid,
            'conversation_id' => $this->deal->conversation->ulid,
            'item_id' => $this->deal->item->ulid,
            'item_title' => $this->deal->item->title,
            'actor_name' => $this->actorName,
        ];
    }

    /**
     * The notification text in the receiver's language.
     */
    public function toPush(User $notifiable): PushMessage
    {
        $locale = $notifiable->locale ?? config('app.locale');
        $params = ['name' => $this->actorName ?? __('messages.push.someone', [], $locale), 'item' => $this->deal->item->title ?? ''];

        return new PushMessage(
            __("messages.push.deal_{$this->type}.title", $params, $locale),
            __("messages.push.deal_{$this->type}.body", $params, $locale),
            ['type' => 'deal', 'deal_id' => $this->deal->ulid, 'conversation_id' => $this->deal->conversation->ulid],
        );
    }
}
