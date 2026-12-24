<?php

namespace App\Http\Controllers\Api\V1\Lookups;

use App\Http\Controllers\Controller;
use App\Http\Resources\ColorResource;
use App\Models\Color;
use App\Support\Http\ApiResponse;
use App\Support\Lookups\LookupCache;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Colours to choose from.
 */
class ColorController extends Controller
{
    /**
     * All colours.
     */
    public function index(Request $request, LookupCache $cache): JsonResponse
    {
        $items = $cache->remember('colors', fn (): array => ColorResource::collection(
            Color::query()->active()->get()
        )->resolve($request));

        return ApiResponse::success($items);
    }
}
