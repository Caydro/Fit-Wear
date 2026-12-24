<?php

namespace App\Http\Middleware;

use App\Support\Http\ApiResponse;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Blocks suspended or banned accounts even while they still hold a valid token.
 */
class EnsureAccountActive
{
    /**
     * Stops a suspended member, even with a token that is still valid.
     */
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if ($user !== null && ! $user->status->canAuthenticate()) {
            return ApiResponse::error(__('messages.auth.account_blocked'), 403, code: 'account_blocked');
        }

        return $next($request);
    }
}
