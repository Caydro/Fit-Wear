<?php

namespace App\Policies;

use App\Models\Address;
use App\Models\User;

/**
 * Only the owner may touch a saved place.
 */
class AddressPolicy
{
    /**
     * Only the owner.
     */
    public function update(User $user, Address $address): bool
    {
        return $address->user_id === $user->id;
    }

    /**
     * Only the owner.
     */
    public function delete(User $user, Address $address): bool
    {
        return $address->user_id === $user->id;
    }
}
