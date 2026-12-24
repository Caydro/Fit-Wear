<?php

namespace App\Http\Controllers\Api\V1\Discovery;

use App\Enums\ItemStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Items\SearchItemsRequest;
use App\Models\Brand;
use App\Models\Category;
use App\Models\Item;
use App\Services\Discovery\ItemSearch;
use App\Services\Discovery\ItemSort;
use App\Support\Http\ApiResponse;
use App\Support\Http\ItemCards;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;

/**
 * Finding items, for members and guests.
 */
class ItemSearchController extends Controller
{
    private const MAP_LIMIT = 300;

    private const COUNT_CAP = 1000;

    private const SIMILAR_LIMIT = 10;

    public function __construct(private ItemSearch $search) {}

    /**
     * The feed and search results: filters, sort, distance, keyset cursor.
     */
    public function index(SearchItemsRequest $request): JsonResponse
    {
        $data = $request->validated();
        $perPage = (int) ($data['per_page'] ?? config('fitwear.pagination.default_per_page'));
        $sort = ItemSort::tryFrom($data['sort'] ?? '') ?? (isset($data['lat']) ? ItemSort::Nearest : ItemSort::Newest);

        $page = $this->search->page($this->filters($data), $sort, $perPage, $data['cursor'] ?? null, $request->user());

        return ApiResponse::success(ItemCards::present($request, $page['items']), meta: [
            'next_cursor' => $page['next_cursor'],
            'per_page' => $perPage,
            'has_more' => $page['next_cursor'] !== null,
            'sort' => $sort->value,
        ]);
    }

    /**
     * Live result count for the filter sheet ("Show 128 items").
     */
    public function count(Request $request): JsonResponse
    {
        $data = $request->validate(SearchItemsRequest::filterRules());
        $count = $this->search->query($this->filters($data), $request->user())->limit(self::COUNT_CAP + 1)->get(['items.id'])->count();

        return ApiResponse::success(['count' => min($count, self::COUNT_CAP), 'capped' => $count > self::COUNT_CAP]);
    }

    /**
     * Markers for the visible map area (public points only).
     */
    public function map(Request $request): JsonResponse
    {
        $data = $request->validate([
            ...SearchItemsRequest::filterRules(),
            'bbox' => ['required', 'string', 'regex:/^-?\d+(\.\d+)?,-?\d+(\.\d+)?,-?\d+(\.\d+)?,-?\d+(\.\d+)?$/'],
        ]);
        [$south, $west, $north, $east] = array_map('floatval', explode(',', $data['bbox']));

        $items = $this->search->query($this->filters(Arr::except($data, ['bbox', 'lat', 'lng', 'radius_km'])), $request->user())
            ->whereBetween('items.public_latitude', [min($south, $north), max($south, $north)])
            ->whereBetween('items.public_longitude', [min($west, $east), max($west, $east)])
            ->with('media')
            ->orderByDesc('items.published_at')
            ->limit(self::MAP_LIMIT)
            ->get();

        return ApiResponse::success($items->map(fn (Item $item): array => [
            'id' => $item->ulid,
            'latitude' => $item->public_latitude,
            'longitude' => $item->public_longitude,
            'deal_type' => $item->deal_type?->value,
            'price' => $item->price_minor === null ? null : ['amount_minor' => $item->price_minor, 'currency' => $item->currency],
            'title' => $item->title,
            'cover_url' => $item->getFirstMedia('photos')?->getUrl('thumb'),
        ])->values(), meta: ['limit' => self::MAP_LIMIT, 'truncated' => $items->count() >= self::MAP_LIMIT]);
    }

    /**
     * "Similar items nearby": same type, closest to the item first.
     */
    public function similar(Request $request, Item $item): JsonResponse
    {
        abort_unless(in_array($item->status, ItemStatus::publiclyVisible(), true) || $item->isOwnedBy($request->user()), 404);

        $filters = ['category_id' => $item->category_id];
        if ($item->public_latitude !== null) {
            $filters += ['lat' => $item->public_latitude, 'lng' => $item->public_longitude];
        }

        $page = $this->search->page($filters, isset($filters['lat']) ? ItemSort::Nearest : ItemSort::Newest, self::SIMILAR_LIMIT + 1, null, $request->user());
        $items = $page['items']->reject(fn (Item $other): bool => $other->id === $item->id)->take(self::SIMILAR_LIMIT)->values();

        return ApiResponse::success(ItemCards::present($request, $items));
    }

    /**
     * Search-as-you-type: brands and item types that start with the text.
     */
    public function suggestions(Request $request): JsonResponse
    {
        $q = trim((string) $request->validate(['q' => ['required', 'string', 'min:1', 'max:60']])['q']);
        $like = addcslashes($q, '%_\\').'%';

        $brands = Brand::query()->approved()
            ->where(fn ($inner) => $inner->where('name', 'like', $like)->orWhere('name_ar', 'like', $like))
            ->orderBy('name')->limit(5)->get()
            ->map(fn (Brand $brand): array => ['type' => 'brand', 'id' => $brand->id, 'label' => $brand->localizedName()]);

        $categories = Category::query()->active()->whereNotNull('parent_id')
            ->where(fn ($inner) => $inner->where('name_en', 'like', $like)->orWhere('name_ar', 'like', $like))
            ->limit(5)->get()
            ->map(fn (Category $category): array => ['type' => 'category', 'id' => $category->id, 'label' => $category->localizedName()]);

        return ApiResponse::success([...$categories, ...$brands]);
    }

    /**
     * @param  array<string, mixed>  $data
     * @return array<string, mixed>
     */
    private function filters(array $data): array
    {
        return Arr::only($data, array_keys(SearchItemsRequest::filterRules()));
    }
}
