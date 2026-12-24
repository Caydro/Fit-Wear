<?php

namespace App\Http\Controllers\Api\V1\Lookups;

use App\Http\Controllers\Controller;
use App\Http\Resources\CityResource;
use App\Models\City;
use App\Support\Http\ApiResponse;
use App\Support\Lookups\LookupCache;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Cities members can choose.
 */
class CityController extends Controller
{
    /**
     * All active cities.
     */
    public function index(Request $request, LookupCache $cache): JsonResponse
    {
        $items = $cache->remember('cities', fn (): array => CityResource::collection(
            City::query()->active()->orderBy('sort')->orderBy('id')->get()
        )->resolve($request));

        return ApiResponse::success($items);
    }
}
