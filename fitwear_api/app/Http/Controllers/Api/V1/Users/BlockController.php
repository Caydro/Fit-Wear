<?php

namespace App\Http\Controllers\Api\V1\Users;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserSummaryResource;
use App\Models\User;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Blocked members can't see each other's items or message each other.
 */
class BlockController extends Controller
{
    /**
     * Members this member blocked.
     */
    public function index(Request $request): JsonResponse
    {
        $users = $request->user()->blockedUsers()->with('profile.city')->orderByDesc('user_blocks.created_at')->get();

        return ApiResponse::success(UserSummaryResource::collection($users)->resolve($request));
    }

    /**
     * Blocks a member: no chats or deals between the two any more.
     */
    public function store(Request $request, User $user): JsonResponse
    {
        if ($user->id === $request->user()->id) {
            throw ValidationException::withMessages(['user' => __('messages.blocks.self')]);
        }

        DB::table('user_blocks')->insertOrIgnore([
            'blocker_id' => $request->user()->id,
            'blocked_id' => $user->id,
            'created_at' => now(),
        ]);

        return ApiResponse::success(['is_blocked' => true], __('messages.blocks.blocked'));
    }

    /**
     * Unblocks a member.
     */
    public function destroy(Request $request, User $user): JsonResponse
    {
        DB::table('user_blocks')->where('blocker_id', $request->user()->id)->where('blocked_id', $user->id)->delete();

        return ApiResponse::success(['is_blocked' => false], __('messages.blocks.unblocked'));
    }
}
