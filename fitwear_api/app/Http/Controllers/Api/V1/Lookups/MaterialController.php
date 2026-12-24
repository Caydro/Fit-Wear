<?php

namespace App\Http\Controllers\Api\V1\Lookups;

use App\Http\Controllers\Controller;
use App\Http\Resources\LookupResource;
use App\Models\Material;
use App\Support\Http\ApiResponse;
use App\Support\Lookups\LookupCache;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Materials to choose from.
 */
class MaterialController extends Controller
{
    /**
     * All active materials.
     */
    public function index(Request $request, LookupCache $cache): JsonResponse
    {
        $items = $cache->remember('materials', fn (): array => LookupResource::collection(
            Material::query()->active()->get()
        )->resolve($request));

        return ApiResponse::success($items);
    }
}
