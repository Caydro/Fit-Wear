<?php

namespace App\Policies;

use App\Enums\ItemStatus;
use App\Models\Item;
use App\Models\User;

/**
 * Who may change a listing.
 */
class ItemPolicy
{
    /**
     * Owners see everything they own; others only see published listings.
     */
    public function view(?User $user, Item $item): bool
    {
        return $item->isOwnedBy($user) || in_array($item->status, ItemStatus::publiclyVisible(), true);
    }

    /**
     * Only the owner, and only while the listing can still be changed.
     */
    public function update(User $user, Item $item): bool
    {
        return $item->isOwnedBy($user) && $item->status->isEditable();
    }

    /**
     * Only the owner, and never while a deal has reserved it.
     */
    public function delete(User $user, Item $item): bool
    {
        return $item->isOwnedBy($user) && $item->status->isDeletable();
    }
}
