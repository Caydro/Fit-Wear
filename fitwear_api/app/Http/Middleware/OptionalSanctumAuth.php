<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Symfony\Component\HttpFoundation\Response;

/**
 * Signs the request in when it carries a valid token, and lets it through as a guest
 * otherwise. Used by public pages that show more to the owner.
 */
class OptionalSanctumAuth
{
    /**
     * Recognises the member if a token is sent, and lets guests pass.
     */
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->bearerToken() !== null && ($user = Auth::guard('sanctum')->user()) !== null) {
            Auth::setUser($user);
        }

        return $next($request);
    }
}
