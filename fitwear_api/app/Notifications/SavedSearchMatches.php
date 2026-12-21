<?php

namespace App\Notifications;

use App\Models\Item;
use App\Models\SavedSearch;
use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Notification;

/**
 * "3 new items match 'Denim jacket M'". Stored in the in-app notification centre;
 * push delivery is added with the notifications milestone.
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
        return ['database'];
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
}
