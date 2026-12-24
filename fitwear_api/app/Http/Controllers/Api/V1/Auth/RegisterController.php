<?php

namespace App\Http\Controllers\Api\V1\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\RegisterRequest;
use App\Http\Resources\MeResource;
use App\Models\User;
use App\Services\Auth\TokenService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;

/**
 * Creating an account with email and password.
 */
class RegisterController extends Controller
{
    /**
     * Creates the account and signs it in.
     */
    public function __invoke(RegisterRequest $request, TokenService $tokens): JsonResponse
    {
        $user = User::query()->create([
            'name' => $request->validated('name'),
            'email' => $request->validated('email'),
            'password' => $request->validated('password'),
            'locale' => app()->getLocale(),
        ]);

        $issued = $tokens->issue($user, $request->validated('device_name'), $request->ip());

        return ApiResponse::success([
            'user' => MeResource::make($user->refresh())->resolve($request),
            'tokens' => $issued->toArray(),
            'is_new_user' => true,
        ], __('messages.auth.registered'), 201);
    }
}
