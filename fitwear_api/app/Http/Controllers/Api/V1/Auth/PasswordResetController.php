<?php

namespace App\Http\Controllers\Api\V1\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\ForgotPasswordRequest;
use App\Http\Requests\Auth\ResetPasswordRequest;
use App\Http\Resources\MeResource;
use App\Services\Auth\PasswordResetService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;

/**
 * A forgotten password, solved with a code sent by email.
 */
class PasswordResetController extends Controller
{
    public function __construct(private PasswordResetService $passwords) {}

    /**
     * Always the same answer, so the endpoint can't be used to find out who has an account.
     */
    public function forgot(ForgotPasswordRequest $request): JsonResponse
    {
        $this->passwords->sendCode($request->validated('email'));

        return ApiResponse::success(
            ['expires_in' => PasswordResetService::CODE_TTL_MINUTES * 60],
            __('messages.password.code_sent'),
            202,
        );
    }

    /**
     * Sets the new password and signs out every other device.
     */
    public function reset(ResetPasswordRequest $request): JsonResponse
    {
        ['user' => $user, 'tokens' => $tokens] = $this->passwords->reset(
            $request->validated('email'),
            $request->validated('code'),
            $request->validated('password'),
            $request->validated('device_name'),
            $request->ip(),
        );

        return ApiResponse::success([
            'user' => MeResource::make($user->refresh())->resolve($request),
            'tokens' => $tokens->toArray(),
            'is_new_user' => false,
        ], __('messages.password.reset_done'));
    }
}
