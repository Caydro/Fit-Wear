<?php

namespace App\Http\Controllers\Api\V1\Lookups;

use App\Http\Controllers\Controller;
use App\Http\Resources\CategoryResource;
use App\Models\Category;
use App\Support\Http\ApiResponse;
use App\Support\Lookups\LookupCache;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Kinds of clothing and shoes.
 */
class CategoryController extends Controller
{
    /**
     * The full two-level category tree with the size systems each type accepts.
     */
    public function index(Request $request, LookupCache $cache): JsonResponse
    {
        $tree = $cache->remember('categories', fn (): array => CategoryResource::collection(
            Category::query()
                ->roots()
                ->active()
                ->with([
                    'sizeSystems:id,code',
                    'children' => fn ($query) => $query->active()->with('sizeSystems:id,code'),
                ])
                ->get()
        )->resolve($request));

        return ApiResponse::success($tree);
    }
}
