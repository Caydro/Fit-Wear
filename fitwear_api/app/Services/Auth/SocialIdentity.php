<?php

namespace App\Services\Auth;

use App\Enums\SocialProvider;

/**
 * Who Google or Apple says this is, after the token was checked.
 */
final readonly class SocialIdentity
{
    public function __construct(
        public SocialProvider $provider,
        public string $providerUserId,
        public ?string $email,
        public bool $emailVerified,
    ) {}
}
