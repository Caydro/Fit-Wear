<?php

namespace App\Http\Controllers\Api\V1\Discovery;

use App\Enums\ItemStatus;
use App\Http\Controllers\Controller;
use App\Models\Item;
use App\Support\Http\ApiResponse;
use App\Support\Http\ItemCards;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Items a member saved.
 */
class FavoriteController extends Controller
{
    /**
     * Saves a live item. Repeating the call is harmless.
     */
    public function store(Request $request, Item $item): JsonResponse
    {
        if ($item->status !== ItemStatus::Active) {
            throw ValidationException::withMessages(['item' => __('messages.discovery.not_available')]);
        }
        if ($item->isOwnedBy($request->user())) {
            throw ValidationException::withMessages(['item' => __('messages.discovery.own_item')]);
        }

        DB::transaction(function () use ($request, $item): void {
            $inserted = DB::table('favorites')->insertOrIgnore([
                'user_id' => $request->user()->id,
                'item_id' => $item->id,
                'created_at' => now(),
            ]);
            if ($inserted > 0) {
                $item->increment('favorites_count');
            }
        });

        return ApiResponse::success(['is_favorite' => true, 'favorites_count' => $item->refresh()->favorites_count], __('messages.discovery.saved'));
    }

    /**
     * Removes an item from the saved ones. Fine to repeat.
     */
    public function destroy(Request $request, Item $item): JsonResponse
    {
        DB::transaction(function () use ($request, $item): void {
            $deleted = DB::table('favorites')->where('user_id', $request->user()->id)->where('item_id', $item->id)->delete();
            if ($deleted > 0 && $item->favorites_count > 0) {
                $item->decrement('favorites_count');
            }
        });

        return ApiResponse::success(['is_favorite' => false, 'favorites_count' => $item->refresh()->favorites_count], __('messages.discovery.removed'));
    }

    /**
     * Saved items, most recently saved first. Sold or paused items stay, with their status.
     */
    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'per_page' => ['nullable', 'integer', 'min:1', 'max:'.config('fitwear.pagination.max_per_page')],
            'cursor' => ['nullable', 'integer', 'min:1'],
        ]);
        $perPage = (int) ($data['per_page'] ?? config('fitwear.pagination.default_per_page'));

        // Keyset on the favourite row id (newest saved first); the cursor is that id.
        $rows = $request->user()->favoriteItems()
            ->whereIn('items.status', array_map(fn (ItemStatus $status): string => $status->value, ItemStatus::publiclyVisible()))
            ->when(isset($data['cursor']), fn ($query) => $query->where('favorites.id', '<', $data['cursor']))
            ->orderByDesc('favorites.id')
            ->limit($perPage + 1)
            ->get(['items.*', 'favorites.id as favorite_id']);

        $hasMore = $rows->count() > $perPage;
        $items = $rows->take($perPage)->values();

        return ApiResponse::success(ItemCards::present($request, $items), meta: [
            'next_cursor' => $hasMore ? (string) $items->last()->favorite_id : null,
            'per_page' => $perPage,
            'has_more' => $hasMore,
        ]);
    }
}
