<?php

namespace App\Services\Auth;

use App\Models\SocialAccount;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;

/**
 * Finds or creates the member behind a verified social identity.
 *
 * An existing email account is linked only when its email was verified. Linking to an
 * unverified email would let someone who registered that address first take over the account
 * ("pre-hijacking"), so that case is refused with 409 and the member signs in another way.
 */
class SocialSignInService
{
    /**
     * @return array{user: User, is_new: bool}
     */
    public function resolve(SocialIdentity $identity, ?string $name): array
    {
        return DB::transaction(function () use ($identity, $name): array {
            $linked = SocialAccount::query()
                ->where('provider', $identity->provider->value)
                ->where('provider_user_id', $identity->providerUserId)
                ->first();

            if ($linked !== null) {
                return ['user' => $linked->user, 'is_new' => false];
            }

            $existing = $identity->email !== null && $identity->emailVerified
                ? User::query()->where('email', $identity->email)->first()
                : null;

            if ($existing !== null && $existing->email_verified_at === null) {
                throw new ConflictHttpException(__('messages.auth.email_in_use'));
            }

            $isNew = $existing === null;
            $user = $existing ?? User::query()->create([
                'name' => $name !== null && trim($name) !== '' ? mb_substr(trim($name), 0, 80) : null,
                'email' => $identity->emailVerified && ! User::query()->where('email', $identity->email)->exists() ? $identity->email : null,
                'locale' => app()->getLocale(),
            ]);

            if ($isNew && $user->email !== null) {
                $user->forceFill(['email_verified_at' => now()])->save();
            }

            $user->socialAccounts()->create([
                'provider' => $identity->provider->value,
                'provider_user_id' => $identity->providerUserId,
                'email' => $identity->email,
            ]);

            return ['user' => $user, 'is_new' => $isNew];
        });
    }
}
