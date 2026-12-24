<?php

namespace App\Http\Controllers\Api\V1\Me;

use App\Http\Controllers\Controller;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Notifications\DatabaseNotification;

/**
 * The in-app notification centre.
 */
class NotificationController extends Controller
{
    /**
     * The member's notifications, newest first, with the number unread.
     */
    public function index(Request $request): JsonResponse
    {
        $page = $request->user()->notifications()
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->cursorPaginate(min(max($request->integer('per_page', 20), 1), (int) config('fitwear.pagination.max_per_page')));

        return ApiResponse::success(collect($page->items())->map(fn (DatabaseNotification $n): array => [
            'id' => $n->id,
            'data' => $n->data,
            'read_at' => $n->read_at?->toIso8601String(),
            'created_at' => $n->created_at?->toIso8601String(),
        ])->values(), meta: [
            'next_cursor' => $page->nextCursor()?->encode(),
            'per_page' => $page->perPage(),
            'has_more' => $page->hasMorePages(),
            'unread' => $request->user()->unreadNotifications()->count(),
        ]);
    }

    /**
     * Marks the given notifications (or all) as read.
     */
    public function read(Request $request): JsonResponse
    {
        $data = $request->validate(['ids' => ['nullable', 'array', 'max:100'], 'ids.*' => ['uuid']]);

        $request->user()->unreadNotifications()
            ->when(isset($data['ids']), fn ($q) => $q->whereIn('id', $data['ids']))
            ->update(['read_at' => now()]);

        return ApiResponse::success(['unread' => $request->user()->unreadNotifications()->count()]);
    }
}
