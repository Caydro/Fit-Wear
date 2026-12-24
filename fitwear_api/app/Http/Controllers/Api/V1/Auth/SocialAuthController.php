<?php

namespace App\Http\Controllers\Api\V1\Auth;

use App\Enums\SocialProvider;
use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\SocialSignInRequest;
use App\Http\Resources\MeResource;
use App\Services\Auth\SocialSignInService;
use App\Services\Auth\SocialTokenVerifier;
use App\Services\Auth\TokenService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;

/**
 * Signing in with Google or Apple.
 */
class SocialAuthController extends Controller
{
    /**
     * Checks the provider's token, then finds or creates the member.
     */
    public function __invoke(
        SocialSignInRequest $request,
        SocialTokenVerifier $verifier,
        SocialSignInService $signIn,
        TokenService $tokens,
    ): JsonResponse {
        $identity = $verifier->verify(
            SocialProvider::from($request->validated('provider')),
            $request->validated('id_token'),
            $request->validated('nonce'),
        );

        ['user' => $user, 'is_new' => $isNew] = $signIn->resolve($identity, $request->validated('name'));

        if (! $user->status->canAuthenticate()) {
            return ApiResponse::error(__('messages.auth.account_blocked'), 403, code: 'account_blocked');
        }

        $issued = $tokens->issue($user, $request->validated('device_name'), $request->ip());

        return ApiResponse::success([
            'user' => MeResource::make($user->refresh())->resolve($request),
            'tokens' => $issued->toArray(),
            'is_new_user' => $isNew,
        ], __('messages.auth.signed_in'), $isNew ? 201 : 200);
    }
}
