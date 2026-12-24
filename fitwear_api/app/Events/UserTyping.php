<?php

namespace App\Events;

use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcastNow;

/**
 * One member is writing in a chat. Never stored.
 */
class UserTyping implements ShouldBroadcastNow
{
    public function __construct(public string $conversationId, public string $userId) {}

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
        return 'user.typing';
    }

    /**
     * @return array<string, string>
     */
    public function broadcastWith(): array
    {
        return ['user_id' => $this->userId];
    }
}
