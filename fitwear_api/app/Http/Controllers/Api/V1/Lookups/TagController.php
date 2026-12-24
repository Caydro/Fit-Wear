<?php

namespace App\Http\Controllers\Api\V1\Lookups;

use App\Http\Controllers\Controller;
use App\Http\Resources\LookupResource;
use App\Models\Tag;
use App\Support\Http\ApiResponse;
use App\Support\Lookups\LookupCache;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Tags that describe style and season.
 */
class TagController extends Controller
{
    /**
     * All active tags.
     */
    public function index(Request $request, LookupCache $cache): JsonResponse
    {
        $items = $cache->remember('tags', fn (): array => LookupResource::collection(
            Tag::query()->active()->get()
        )->resolve($request));

        return ApiResponse::success($items);
    }
}
