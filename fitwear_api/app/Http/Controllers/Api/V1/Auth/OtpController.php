<?php

namespace App\Http\Controllers\Api\V1\Auth;

use App\Enums\OtpPurpose;
use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\SendOtpRequest;
use App\Http\Requests\Auth\VerifyOtpRequest;
use App\Http\Resources\MeResource;
use App\Models\User;
use App\Services\Auth\OtpService;
use App\Services\Auth\TokenService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;

/**
 * Signing in with a code sent by SMS.
 */
class OtpController extends Controller
{
    public function __construct(private OtpService $otp, private TokenService $tokens) {}

    /**
     * Sends a code. The answer is the same whether or not the number has an account.
     */
    public function send(SendOtpRequest $request): JsonResponse
    {
        $result = $this->otp->send($request->validated('phone'), $request->purpose(), $request->ip());

        return ApiResponse::success($result, __('messages.otp.sent'), 202);
    }

    /**
     * Verifies the code, then signs the user in, creating the account on first sign-in.
     */
    public function verify(VerifyOtpRequest $request): JsonResponse
    {
        $phone = $request->validated('phone');

        $this->otp->verify($phone, OtpPurpose::Login, $request->validated('code'));

        $user = User::query()->where('phone_e164', $phone)->first();
        $isNewUser = $user === null;

        if ($isNewUser) {
            $user = User::query()->create([
                'phone_e164' => $phone,
                'locale' => app()->getLocale(),
            ]);
        }

        if ($user->phone_verified_at === null) {
            $user->forceFill(['phone_verified_at' => now()])->save();
        }

        if (! $user->status->canAuthenticate()) {
            return ApiResponse::error(__('messages.auth.account_blocked'), 403, code: 'account_blocked');
        }

        $tokens = $this->tokens->issue($user, $request->validated('device_name'), $request->ip());

        return ApiResponse::success([
            'user' => MeResource::make($user->refresh())->resolve($request),
            'tokens' => $tokens->toArray(),
            'is_new_user' => $isNewUser,
        ], __('messages.auth.signed_in'), $isNewUser ? 201 : 200);
    }
}
