<?php

namespace App\Policies;

use App\Enums\ItemStatus;
use App\Models\Item;
use App\Models\User;

class ItemPolicy
{
    /**
     * Owners see everything they own; others only see published listings.
     */
    public function view(?User $user, Item $item): bool
    {
        return $item->isOwnedBy($user) || in_array($item->status, ItemStatus::publiclyVisible(), true);
    }

    public function update(User $user, Item $item): bool
    {
        return $item->isOwnedBy($user) && $item->status->isEditable();
    }

    public function delete(User $user, Item $item): bool
    {
        return $item->isOwnedBy($user) && $item->status->isDeletable();
    }
}
