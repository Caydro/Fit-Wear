<?php

namespace App\Support\Http;

use Illuminate\Http\JsonResponse;

/**
 * The one response envelope used by every API endpoint.
 *
 * Success: { success: true, message, data, meta? }
 * Failure: { success: false, message, errors? }
 */
class ApiResponse
{
    /**
     * @param  array<string, mixed>|null  $meta
     * @param  array<string, string>  $headers
     */
    public static function success(mixed $data = null, ?string $message = null, int $status = 200, ?array $meta = null, array $headers = []): JsonResponse
    {
        $body = [
            'success' => true,
            'message' => $message ?? __('messages.ok'),
            'data' => $data,
        ];

        if ($meta !== null) {
            $body['meta'] = $meta;
        }

        return response()->json($body, $status, $headers);
    }

    /**
     * @param  array<string, list<string>>|null  $errors
     * @param  array<string, string>  $headers
     */
    public static function error(string $message, int $status, ?array $errors = null, array $headers = [], ?string $code = null): JsonResponse
    {
        $body = [
            'success' => false,
            'message' => $message,
        ];

        if ($code !== null) {
            $body['code'] = $code;
        }

        if ($errors !== null) {
            $body['errors'] = $errors;
        }

        return response()->json($body, $status, $headers);
    }
}
