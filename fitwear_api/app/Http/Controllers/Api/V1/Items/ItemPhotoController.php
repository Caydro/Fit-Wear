<?php

namespace App\Http\Controllers\Api\V1\Items;

use App\Http\Controllers\Controller;
use App\Http\Resources\ItemPhotoResource;
use App\Models\Item;
use App\Services\Listing\ListingService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\File;
use Spatie\MediaLibrary\MediaCollections\Models\Media;

/**
 * The photos of a listing.
 */
class ItemPhotoController extends Controller
{
    public function __construct(private ListingService $listings) {}

    /**
     * Adds a photo.
     */
    public function store(Request $request, Item $item): JsonResponse
    {
        Gate::authorize('update', $item);
        $request->validate([
            'photo' => ['required', File::image()->types(['jpg', 'jpeg', 'png', 'webp'])->max(10 * 1024)->dimensions(
                Rule::dimensions()->minWidth(300)->minHeight(300)->maxWidth(8000)->maxHeight(8000),
            )],
        ]);

        $media = $this->listings->addPhoto($item, $request->file('photo'));

        return ApiResponse::success(ItemPhotoResource::make($media)->resolve($request), __('messages.listing.photo_added'), 201);
    }

    /**
     * Removes a photo. A live listing keeps at least one.
     */
    public function destroy(Request $request, Item $item, Media $media): JsonResponse
    {
        Gate::authorize('update', $item);
        $this->listings->deletePhoto($item, $media);

        return ApiResponse::success(null, __('messages.listing.photo_removed'));
    }

    /**
     * Changes the order; the first photo is the cover.
     */
    public function order(Request $request, Item $item): JsonResponse
    {
        Gate::authorize('update', $item);
        $data = $request->validate([
            'ids' => ['required', 'array', 'min:1', 'max:'.Item::MAX_PHOTOS],
            'ids.*' => ['integer', 'distinct'],
        ]);

        $this->listings->reorderPhotos($item, $data['ids']);

        return ApiResponse::success(
            ItemPhotoResource::collection($item->refresh()->getMedia('photos'))->resolve($request),
            __('messages.listing.saved'),
        );
    }
}
