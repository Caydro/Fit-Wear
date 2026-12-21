<?php

namespace App\Services\Auth;

use App\Enums\SocialProvider;

final readonly class SocialIdentity
{
    public function __construct(
        public SocialProvider $provider,
        public string $providerUserId,
        public ?string $email,
        public bool $emailVerified,
    ) {}
}
