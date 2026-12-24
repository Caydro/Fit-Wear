<?php

namespace App\Enums;

/**
 * Whether an account may be used.
 */
enum UserStatus: string
{
    case Active = 'active';
    case Warned = 'warned';
    case Suspended = 'suspended';
    case Banned = 'banned';

    /**
     * Whether a user with this status may sign in and use the API.
     */
    public function canAuthenticate(): bool
    {
        return in_array($this, [self::Active, self::Warned], true);
    }
}
