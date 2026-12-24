<?php

namespace App\Http\Controllers\Api\V1\Lookups;

use App\Http\Controllers\Controller;
use App\Http\Requests\Lookups\BrandIndexRequest;
use App\Http\Resources\BrandResource;
use App\Models\Brand;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;

/**
 * Brands to choose from.
 */
class BrandController extends Controller
{
    /**
     * Brand search for the listing form and filters. Cursor paginated, alphabetical.
     */
    public function index(BrandIndexRequest $request): JsonResponse
    {
        $search = trim((string) $request->validated('search', ''));

        $brands = Brand::query()
            ->approved()
            ->when($search !== '', function ($query) use ($search): void {
                $escaped = addcslashes($search, '%_\\');
                $query->where(fn ($inner) => $inner
                    ->where('name', 'like', $escaped.'%')
                    ->orWhere('name_ar', 'like', $escaped.'%'));
            })
            ->when($request->boolean('local_only'), fn ($query) => $query->where('is_local', true))
            ->orderBy('name')
            ->orderBy('id')
            ->cursorPaginate($request->perPage());

        return ApiResponse::success(
            BrandResource::collection($brands->items())->resolve($request),
            meta: [
                'next_cursor' => $brands->nextCursor()?->encode(),
                'per_page' => $brands->perPage(),
                'has_more' => $brands->hasMorePages(),
            ],
        );
    }
}
