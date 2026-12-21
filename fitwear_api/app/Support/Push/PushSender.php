<?php

namespace App\Support\Push;

/**
 * Sends push notifications to device tokens. Swap the provider by binding another implementation.
 */
interface PushSender
{
    /**
     * @param  list<string>  $tokens
     * @return list<string> Tokens the provider says are no longer valid.
     */
    public function send(array $tokens, PushMessage $message): array;
}
