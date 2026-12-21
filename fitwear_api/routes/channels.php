<?php

use App\Models\Conversation;
use App\Models\User;
use Illuminate\Support\Facades\Broadcast;

// A member's own channel: deal updates and inbox changes.
Broadcast::channel('users.{ulid}', fn (User $user, string $ulid): bool => $user->ulid === $ulid);

// One chat: only its two members.
Broadcast::channel('conversations.{ulid}', function (User $user, string $ulid): bool {
    $conversation = Conversation::query()->where('ulid', $ulid)->first();

    return $conversation?->involves($user) ?? false;
});
