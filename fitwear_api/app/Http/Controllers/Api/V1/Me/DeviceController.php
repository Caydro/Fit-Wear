<?php

namespace App\Http\Controllers\Api\V1\Me;

use App\Http\Controllers\Controller;
use App\Models\DeviceToken;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * Push tokens. A token moves to whoever registered it last (shared phones).
 */
class DeviceController extends Controller
{
    /**
     * Remembers this phone for notifications.
     */
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'token' => ['required', 'string', 'max:512'],
            'platform' => ['required', Rule::in(['android', 'ios'])],
        ]);

        DeviceToken::query()->updateOrCreate(
            ['token_hash' => hash('sha256', $data['token'])],
            ['user_id' => $request->user()->id, 'token' => $data['token'], 'platform' => $data['platform'], 'last_used_at' => now()],
        );

        return ApiResponse::success(null, status: 201);
    }

    /**
     * Stops notifications on this phone, e.g. when signing out.
     */
    public function destroy(Request $request): JsonResponse
    {
        $data = $request->validate(['token' => ['required', 'string', 'max:512']]);

        DeviceToken::query()->where('user_id', $request->user()->id)
            ->where('token_hash', hash('sha256', $data['token']))->delete();

        return ApiResponse::success(null);
    }
}
