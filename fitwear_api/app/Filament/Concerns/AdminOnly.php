<?php

namespace App\Filament\Concerns;

use App\Models\User;

/**
 * Money, fees and settings: admins only, moderators don't see these screens.
 */
trait AdminOnly
{
    /**
     * Moderators don't see these pages at all.
     */
    public static function canViewAny(): bool
    {
        $user = auth()->user();

        return $user instanceof User && $user->isAdmin();
    }
}
