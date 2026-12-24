<?php

namespace App\Events;

use App\Models\Deal;
use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcastNow;

/**
 * A deal changed; open screens reload it.
 */
class DealUpdated implements ShouldBroadcastNow
{
    public function __construct(public Deal $deal) {}

    /**
     * @return list<PrivateChannel>
     */
    public function broadcastOn(): array
    {
        return [
            new PrivateChannel('users.'.$this->deal->buyer->ulid),
            new PrivateChannel('users.'.$this->deal->seller->ulid),
        ];
    }

    /**
     * The event name the app listens for.
     */
    public function broadcastAs(): string
    {
        return 'deal.updated';
    }

    /**
     * @return array<string, mixed>
     */
    public function broadcastWith(): array
    {
        return [
            'deal_id' => $this->deal->ulid,
            'status' => $this->deal->status->value,
            'conversation_id' => $this->deal->conversation->ulid,
        ];
    }
}
