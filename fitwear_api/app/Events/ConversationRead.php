<?php

namespace App\Events;

use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcastNow;

/**
 * Read receipt: [readerId] has read everything up to [readAt].
 */
class ConversationRead implements ShouldBroadcastNow
{
    public function __construct(public string $conversationId, public string $readerId, public string $readAt) {}

    /**
     * Only the two members of the chat hear it.
     */
    public function broadcastOn(): PrivateChannel
    {
        return new PrivateChannel('conversations.'.$this->conversationId);
    }

    /**
     * The event name the app listens for.
     */
    public function broadcastAs(): string
    {
        return 'conversation.read';
    }

    /**
     * @return array<string, string>
     */
    public function broadcastWith(): array
    {
        return ['reader_id' => $this->readerId, 'read_at' => $this->readAt];
    }
}
