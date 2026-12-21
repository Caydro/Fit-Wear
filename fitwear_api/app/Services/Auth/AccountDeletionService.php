<?php

namespace App\Services\Auth;

use App\Models\User;
use Illuminate\Support\Facades\DB;

/**
 * Deletes a member's account from inside the app (required by Apple and Google).
 * Personal data is erased and the row is soft-deleted so foreign keys from future
 * records (deals, ledger entries) stay valid without pointing at personal data.
 */
class AccountDeletionService
{
    public function __construct(private TokenService $tokens) {}

    public function delete(User $user): void
    {
        DB::transaction(function () use ($user): void {
            $this->tokens->revokeAll($user);
            $user->clearMediaCollection('avatar');
            // Listings go with the account, photos included.
            $user->items()->get()->each(function ($item): void {
                $item->clearMediaCollection('photos');
                $item->delete();
            });
            $user->sizes()->delete();
            $user->addresses()->delete();
            $user->socialAccounts()->delete();
            $user->profile()?->delete();

            $user->forceFill([
                'name' => null,
                'email' => null,
                'email_verified_at' => null,
                'phone_e164' => null,
                'phone_verified_at' => null,
                'password' => null,
                'remember_token' => null,
            ])->save();

            $user->delete();
        });
    }
}
