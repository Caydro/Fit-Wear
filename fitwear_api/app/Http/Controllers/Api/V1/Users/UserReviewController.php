<?php

namespace App\Http\Controllers\Api\V1\Users;

use App\Http\Controllers\Controller;
use App\Http\Resources\ReviewResource;
use App\Models\Review;
use App\Models\User;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * What others wrote about a member.
 */
class UserReviewController extends Controller
{
    /**
     * A member's reviews, newest first.
     */
    public function index(Request $request, User $user): JsonResponse
    {
        $page = Review::query()
            ->where('reviewee_id', $user->id)
            ->with('reviewer')
            ->orderByDesc('id')
            ->cursorPaginate(min(max($request->integer('per_page', 20), 1), (int) config('fitwear.pagination.max_per_page')));

        return ApiResponse::success(ReviewResource::collection($page->items())->resolve($request), meta: [
            'next_cursor' => $page->nextCursor()?->encode(),
            'per_page' => $page->perPage(),
            'has_more' => $page->hasMorePages(),
        ]);
    }
}
