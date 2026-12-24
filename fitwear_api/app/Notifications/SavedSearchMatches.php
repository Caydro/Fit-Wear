<?php

namespace App\Notifications;

use App\Models\Item;
use App\Models\SavedSearch;
use App\Models\User;
use App\Notifications\Channels\PushChannel;
use App\Support\Push\PushMessage;
use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Notification;

/**
 * "3 new items match 'Denim jacket M'": in-app notification centre and push.
 */
class SavedSearchMatches extends Notification
{
    use Queueable;

    public function __construct(private SavedSearch $search, private int $count, private Item $first) {}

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
            'type' => 'saved_search_match',
            'saved_search_id' => $this->search->ulid,
            'saved_search_name' => $this->search->name,
            'count' => $this->count,
            'item_id' => $this->first->ulid,
            'item_title' => $this->first->title,
        ];
    }

    /**
     * How many new items match, and which search it was.
     */
    public function toPush(User $notifiable): PushMessage
    {
        $locale = $notifiable->locale ?? config('app.locale');

        return new PushMessage(
            __('messages.push.saved_search.title', ['name' => $this->search->name], $locale),
            trans_choice('messages.push.saved_search.body', $this->count, ['count' => $this->count], $locale),
            ['type' => 'saved_search', 'saved_search_id' => $this->search->ulid],
        );
    }
}
