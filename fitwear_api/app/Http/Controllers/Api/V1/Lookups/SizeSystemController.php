<?php

namespace App\Http\Controllers\Api\V1\Lookups;

use App\Http\Controllers\Controller;
use App\Http\Resources\SizeSystemResource;
use App\Models\SizeSystem;
use App\Support\Http\ApiResponse;
use App\Support\Lookups\LookupCache;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Ways of sizing clothes and shoes.
 */
class SizeSystemController extends Controller
{
    /**
     * All size systems with their sizes.
     */
    public function index(Request $request, LookupCache $cache): JsonResponse
    {
        $systems = $cache->remember('size_systems', fn (): array => SizeSystemResource::collection(
            SizeSystem::query()->with('values')->orderBy('sort')->orderBy('id')->get()
        )->resolve($request));

        return ApiResponse::success($systems);
    }
}
