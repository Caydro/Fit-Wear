<?php

namespace App\Http\Controllers\Api\V1\Auth;

use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\LoginRequest;
use App\Http\Resources\MeResource;
use App\Models\User;
use App\Services\Auth\TokenService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

/**
 * Signing in with email and password, and signing out.
 */
class SessionController extends Controller
{
    /** A valid bcrypt hash (cost 12, like real ones) of a random string that was thrown away. */
    private const NO_MATCH_HASH = '$2y$12$osoa1if2XMLpfP3nN6D7He420TdBszLMLTutW9OK4GOmiaMcCEVNi';

    public function __construct(private TokenService $tokens) {}

    /**
     * Email and password sign-in.
     */
    public function store(LoginRequest $request): JsonResponse
    {
        $user = User::query()->where('email', $request->validated('email'))->first();

        // An unknown email is compared too, against a hash nothing matches: answering faster
        // would tell an attacker which emails have an account.
        $matches = Hash::check($request->validated('password'), $user?->password ?? self::NO_MATCH_HASH);

        if ($user === null || $user->password === null || ! $matches) {
            throw ValidationException::withMessages(['email' => __('auth.failed')]);
        }

        if (! $user->status->canAuthenticate()) {
            return ApiResponse::error(__('messages.auth.account_blocked'), 403, code: 'account_blocked');
        }

        $issued = $this->tokens->issue($user, $request->validated('device_name'), $request->ip());

        return ApiResponse::success([
            'user' => MeResource::make($user)->resolve($request),
            'tokens' => $issued->toArray(),
            'is_new_user' => false,
        ], __('messages.auth.signed_in'));
    }

    /**
     * Signs out this device: the current access token and its refresh-token family.
     */
    public function destroy(Request $request): JsonResponse
    {
        $token = $request->user()->currentAccessToken();
        $family = $token->getAttribute('refresh_family');

        if (is_string($family)) {
            $this->tokens->revokeFamily($family);
        }

        $token->delete();

        return ApiResponse::success(null, __('messages.auth.signed_out'));
    }

    /**
     * Signs out every device of this user.
     */
    public function destroyAll(Request $request): JsonResponse
    {
        $this->tokens->revokeAll($request->user());

        return ApiResponse::success(null, __('messages.auth.signed_out_everywhere'));
    }
}
