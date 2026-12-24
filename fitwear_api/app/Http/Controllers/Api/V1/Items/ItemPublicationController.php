<?php

namespace App\Http\Controllers\Api\V1\Items;

use App\Enums\ItemStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\ItemResource;
use App\Models\Item;
use App\Services\Listing\ListingService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

/**
 * Putting a listing online, pausing it and bringing it back.
 */
class ItemPublicationController extends Controller
{
    public function __construct(private ListingService $listings) {}

    /**
     * Publishes a draft (or republishes a paused listing).
     */
    public function store(Request $request, Item $item): JsonResponse
    {
        Gate::authorize('update', $item);
        $this->listings->publish($item, $request->user());

        return ApiResponse::success(
            ItemResource::make($item->load(ItemController::DETAIL_RELATIONS))->resolve($request),
            __('messages.listing.published'),
        );
    }

    /**
     * Owner pauses or resumes a live listing.
     */
    public function update(Request $request, Item $item): JsonResponse
    {
        Gate::authorize('update', $item);
        $data = $request->validate(['status' => ['required', Rule::in([ItemStatus::Active->value, ItemStatus::Paused->value])]]);

        if (! in_array($item->status, [ItemStatus::Active, ItemStatus::Paused], true)) {
            throw ValidationException::withMessages(['status' => __('messages.listing.status_not_allowed')]);
        }

        if ($data['status'] === ItemStatus::Active->value) {
            $this->listings->publish($item, $request->user());
        } else {
            $item->forceFill(['status' => ItemStatus::Paused])->save();
        }

        return ApiResponse::success(
            ItemResource::make($item->load(ItemController::DETAIL_RELATIONS))->resolve($request),
            __('messages.listing.saved'),
        );
    }
}
