<?php

namespace App\Events;

use App\Http\Resources\MessageResource;
use App\Models\Message;
use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcastNow;

/**
 * A new chat message: to the open chat and to both members' inboxes.
 */
class MessageSent implements ShouldBroadcastNow
{
    public function __construct(public Message $message) {}

    /**
     * @return list<PrivateChannel>
     */
    public function broadcastOn(): array
    {
        $conversation = $this->message->conversation;

        return [
            new PrivateChannel('conversations.'.$conversation->ulid),
            new PrivateChannel('users.'.$conversation->buyer->ulid),
            new PrivateChannel('users.'.$conversation->seller->ulid),
        ];
    }

    /**
     * The event name the app listens for.
     */
    public function broadcastAs(): string
    {
        return 'message.sent';
    }

    /**
     * @return array<string, mixed>
     */
    public function broadcastWith(): array
    {
        return [
            'conversation_id' => $this->message->conversation->ulid,
            'message' => (new MessageResource($this->message))->resolve(),
        ];
    }
}
