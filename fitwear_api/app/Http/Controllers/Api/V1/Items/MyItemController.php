<?php

namespace App\Http\Controllers\Api\V1\Items;

use App\Enums\ItemStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\ItemCardResource;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * A member's own listings by status.
 */
class MyItemController extends Controller
{
    /**
     * The owner's listings by status group, newest change first.
     */
    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'status' => ['nullable', Rule::in(['active', 'draft', 'paused', 'closed'])],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:'.config('fitwear.pagination.max_per_page')],
            'cursor' => ['nullable', 'string', 'max:512'],
        ]);

        $statuses = match ($data['status'] ?? 'active') {
            'draft' => [ItemStatus::Draft],
            'paused' => [ItemStatus::Paused, ItemStatus::PendingReview, ItemStatus::Hidden],
            'closed' => [ItemStatus::Reserved, ItemStatus::Sold, ItemStatus::Exchanged, ItemStatus::GivenAway],
            default => [ItemStatus::Active],
        };

        $items = $request->user()->items()
            ->whereIn('status', array_map(fn (ItemStatus $status): string => $status->value, $statuses))
            ->with(['media', 'sizeValue', 'city'])
            ->orderByDesc('updated_at')
            ->orderByDesc('id')
            ->cursorPaginate((int) ($data['per_page'] ?? config('fitwear.pagination.default_per_page')));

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
