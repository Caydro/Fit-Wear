<?php

namespace App\Enums;

/**
 * Staff roles open the admin panel. Moderators handle content and reports; only admins
 * touch money, fees and settings.
 */
enum UserRole: string
{
    case Member = 'member';
    case Moderator = 'moderator';
    case Admin = 'admin';

    /**
     * May open the admin panel.
     */
    public function isStaff(): bool
    {
        return $this !== self::Member;
    }
}
