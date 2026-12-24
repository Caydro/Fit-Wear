<?php

namespace App\Services\Auth;

use App\Enums\DealStatus;
use App\Enums\PayoutStatus;
use App\Exceptions\ApiException;
use App\Models\DataExport;
use App\Models\Deal;
use App\Models\Payout;
use App\Models\User;
use App\Services\Money\PayoutService;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

/**
 * Deletes a member's account from inside the app (required by Apple and Google).
 * Personal data is erased and the row is soft-deleted so foreign keys from future
 * records (deals, ledger entries) stay valid without pointing at personal data.
 */
class AccountDeletionService
{
    public function __construct(private TokenService $tokens, private PayoutService $payouts) {}

    /**
     * @throws ApiException while a deal is in progress or the member still has money with us
     */
    public function delete(User $user): void
    {
        $this->assertNothingOwed($user);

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
            $user->savedSearches()->delete();
            // Otherwise this phone would keep getting notifications.
            $user->deviceTokens()->delete();
            DataExport::query()->where('user_id', $user->id)->get()->each(function (DataExport $export): void {
                if ($export->path !== null) {
                    Storage::disk('local')->delete($export->path);
                }
                $export->delete();
            });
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

    /**
     * Someone is waiting for this member, or would lose money if the account disappeared now.
     */
    private function assertNothingOwed(User $user): void
    {
        $inProgress = Deal::query()
            ->where(fn ($q) => $q->where('buyer_id', $user->id)->orWhere('seller_id', $user->id))
            ->whereIn('status', DealStatus::values(DealStatus::inProgress()))
            ->exists();
        if ($inProgress) {
            throw new ApiException(409, __('messages.account.deals_in_progress'), 'deals_in_progress');
        }

        $openPayout = Payout::query()->where('user_id', $user->id)
            ->whereIn('status', [PayoutStatus::Requested->value, PayoutStatus::Approved->value])
            ->exists();
        if ($openPayout || $this->payouts->summary($user)['available_minor'] > 0) {
            throw new ApiException(409, __('messages.account.wallet_not_empty'), 'wallet_not_empty');
        }
    }
}
