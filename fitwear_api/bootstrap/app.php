<?php

use App\Exceptions\ApiException;
use App\Http\Middleware\EnsureAccountActive;
use App\Http\Middleware\EnsureIdempotency;
use App\Http\Middleware\OptionalSanctumAuth;
use App\Http\Middleware\SecurityHeaders;
use App\Http\Middleware\SetLocaleFromHeader;
use App\Support\Http\ApiResponse;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withBroadcasting(
        __DIR__.'/../routes/channels.php',
        ['prefix' => 'api/v1', 'middleware' => ['auth:sanctum', 'active']],
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // Global, so even unmatched routes (404) are localized and carry security headers.
        $middleware->append([SetLocaleFromHeader::class, SecurityHeaders::class]);
        $middleware->alias([
            'idempotent' => EnsureIdempotency::class,
            'active' => EnsureAccountActive::class,
            'auth.optional' => OptionalSanctumAuth::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*') || $request->expectsJson(),
        );

        // Every API error uses the same envelope: { success: false, message, code?, errors? }.
        $exceptions->render(function (Throwable $e, Request $request) {
            if (! $request->is('api/*')) {
                return null;
            }

            return match (true) {
                $e instanceof ApiException => ApiResponse::error($e->getMessage(), $e->status, code: $e->errorCode),
                $e instanceof ValidationException => ApiResponse::error(
                    __('messages.validation_failed'), 422, $e->errors(), code: 'validation_failed',
                ),
                $e instanceof AuthenticationException => ApiResponse::error(
                    $e->getMessage() !== 'Unauthenticated.' ? $e->getMessage() : __('messages.unauthenticated'),
                    401, code: 'unauthenticated',
                ),
                $e instanceof AuthorizationException, $e instanceof AccessDeniedHttpException => ApiResponse::error(
                    __('messages.forbidden'), 403, code: 'forbidden',
                ),
                $e instanceof ModelNotFoundException, $e instanceof NotFoundHttpException => ApiResponse::error(
                    __('messages.not_found'), 404, code: 'not_found',
                ),
                $e instanceof ThrottleRequestsException => ApiResponse::error(
                    $e->getMessage() !== 'Too Many Attempts.' ? $e->getMessage() : __('messages.too_many_requests'),
                    429, headers: $e->getHeaders(), code: 'rate_limited',
                ),
                $e instanceof HttpExceptionInterface => ApiResponse::error(
                    $e->getStatusCode() >= 500 ? __('messages.server_error') : ($e->getMessage() ?: __('messages.request_failed')),
                    $e->getStatusCode(), headers: $e->getHeaders(),
                ),
                // Never leak internals; details stay in the server log.
                default => ApiResponse::error(__('messages.server_error'), 500, code: 'server_error'),
            };
        });
    })->create();
