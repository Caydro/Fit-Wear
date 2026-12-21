<?php

namespace App\Http\Controllers\Api\V1\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\RefreshTokenRequest;
use App\Services\Auth\TokenService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;

class TokenRefreshController extends Controller
{
    public function __invoke(RefreshTokenRequest $request, TokenService $tokens): JsonResponse
    {
        $issued = $tokens->refresh($request->validated('refresh_token'), $request->ip());

        return ApiResponse::success(['tokens' => $issued->toArray()], __('messages.auth.refreshed'));
    }
}
