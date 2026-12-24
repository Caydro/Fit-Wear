<?php

namespace App\Filament\Concerns;

use Illuminate\Database\Eloquent\Model;

/**
 * Staff act through audited actions (AdminActions), never by editing rows directly.
 * Resources that use this are read-only for everyone.
 */
trait StaffResource
{
    /**
     * Records come from the app, never from the panel.
     */
    public static function canCreate(): bool
    {
        return false;
    }

    /**
     * Changes go through AdminActions, which checks and logs them.
     */
    public static function canEdit(Model $record): bool
    {
        return false;
    }

    /**
     * Nothing is deleted from the panel; history must stay complete.
     */
    public static function canDelete(Model $record): bool
    {
        return false;
    }

    /**
     * Nothing is deleted from the panel; history must stay complete.
     */
    public static function canDeleteAny(): bool
    {
        return false;
    }
}
