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

    public function broadcastOn(): PrivateChannel
    {
        return new PrivateChannel('conversations.'.$this->conversationId);
    }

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
