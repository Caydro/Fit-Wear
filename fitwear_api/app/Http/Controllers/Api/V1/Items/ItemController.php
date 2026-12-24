<?php

namespace App\Http\Controllers\Api\V1\Items;

use App\Enums\ItemStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Items\SaveItemRequest;
use App\Http\Resources\ItemResource;
use App\Models\Item;
use App\Services\Listing\ListingService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;

/**
 * A member's listings, and the public page of an item.
 */
class ItemController extends Controller
{
    public const DETAIL_RELATIONS = [
        'category.parent', 'category.sizeSystems', 'brand', 'sizeValue.sizeSystem', 'materials', 'colors',
        'tags', 'media', 'city', 'user.profile.city', 'user.media',
    ];

    public function __construct(private ListingService $listings) {}

    /**
     * Starts a draft (all fields optional). Send an Idempotency-Key so retries don't duplicate.
     */
    public function store(SaveItemRequest $request): JsonResponse
    {
        $item = new Item;
        $item->user()->associate($request->user());
        $this->listings->save($item, $request->validated());

        return $this->present($request, $item, 201, __('messages.listing.draft_saved'));
    }

    /**
     * The item's page. Only its owner sees drafts and the exact place.
     */
    public function show(Request $request, Item $item): JsonResponse
    {
        Gate::authorize('view', $item);

        if (! $item->isOwnedBy($request->user()) && $item->status === ItemStatus::Active) {
            $this->countView($request, $item);
        }

        return $this->present($request, $item);
    }

    /**
     * Saves changes, field by field.
     */
    public function update(SaveItemRequest $request, Item $item): JsonResponse
    {
        Gate::authorize('update', $item);
        $this->listings->save($item, $request->validated());

        return $this->present($request, $item, 200, __('messages.listing.saved'));
    }

    /**
     * Removes a listing that isn't part of an agreed deal.
     */
    public function destroy(Request $request, Item $item): JsonResponse
    {
        Gate::authorize('delete', $item);
        $item->delete();

        return ApiResponse::success(null, __('messages.listing.deleted'));
    }

    private function present(Request $request, Item $item, int $status = 200, ?string $message = null): JsonResponse
    {
        $item->load(self::DETAIL_RELATIONS);
        $resource = ItemResource::make($item);

        if ($item->isOwnedBy($request->user())) {
            $resource->withMissingFields($this->listings->missingFields($item));
        }

        return ApiResponse::success($resource->resolve($request), $message, $status);
    }

    /**
     * One view per person per day; the counter only moves on the first.
     */
    private function countView(Request $request, Item $item): void
    {
        $viewer = $request->user()?->getAuthIdentifier() ?? $request->ip().'|'.$request->userAgent();
        $inserted = DB::table('item_views')->insertOrIgnore([
            'item_id' => $item->id,
            'viewer_hash' => hash('sha256', (string) $viewer),
            'viewed_on' => now()->toDateString(),
        ]);

        if ($inserted > 0) {
            $item->increment('views_count');
        }
    }
}
