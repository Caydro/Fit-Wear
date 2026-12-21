<?php

namespace App\Support\Push;

/**
 * A push notification. [data] values must be strings (FCM requirement).
 */
final readonly class PushMessage
{
    /**
     * @param  array<string, string>  $data
     */
    public function __construct(
        public string $title,
        public string $body,
        public array $data = [],
    ) {}
}
