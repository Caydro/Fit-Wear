<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\ItemStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\ItemCardResource;
use App\Http\Resources\UserSummaryResource;
use App\Models\User;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * S24: another member's public profile and their live listings.
 */
class UserController extends Controller
{
    /**
     * A member's public profile. Never phone, email or exact place.
     */
    public function show(Request $request, User $user): JsonResponse
    {
        $user->load(['profile.city', 'media']);

        return ApiResponse::success([
            ...UserSummaryResource::make($user)->resolve($request),
            'bio' => $user->profile?->bio,
            'active_items_count' => $user->items()->where('status', ItemStatus::Active->value)->count(),
        ]);
    }

    /**
     * A member's live items.
     */
    public function items(Request $request, User $user): JsonResponse
    {
        $perPage = min(max($request->integer('per_page', config('fitwear.pagination.default_per_page')), 1), config('fitwear.pagination.max_per_page'));

        $items = $user->items()
            ->where('status', ItemStatus::Active->value)
            ->with(['media', 'sizeValue', 'city'])
            ->orderByDesc('published_at')
            ->orderByDesc('id')
            ->cursorPaginate($perPage);

        return ApiResponse::success(
            ItemCardResource::collection($items->items())->resolve($request),
            meta: [
                'next_cursor' => $items->nextCursor()?->encode(),
                'per_page' => $items->perPage(),
                'has_more' => $items->hasMorePages(),
            ],
        );
    }
}
