<?php

namespace App\Services\Discovery;

use App\Enums\ItemStatus;
use App\Models\Brand;
use App\Models\Category;
use App\Models\Item;
use App\Models\User;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Validation\ValidationException;

/**
 * Finds live items for the feed, search, map and saved-search alerts.
 *
 * Distance is measured from the item's public (fuzzed) point, never the exact one, and
 * rounded for display. Pagination is keyset-based on (sort value, id) so every sort,
 * including distance and popularity, pages without duplicates or gaps.
 */
class ItemSearch
{
    private const KM_PER_DEGREE = 111.32;

    private const TEXT_MATCH_LIMIT = 1000;

    private const NO_PRICE_HIGH = 999_999_999_999;

    /**
     * Base query with every filter applied, plus `distance_km` when a point is given.
     *
     * @param  array<string, mixed>  $filters  Validated SearchItemsRequest::filterRules() data.
     * @return Builder<Item>
     */
    public function query(array $filters, ?User $viewer = null): Builder
    {
        $query = Item::query()
            ->select('items.*')
            ->where('items.status', ItemStatus::Active->value);

        if ($viewer !== null) {
            // Members don't see their own items, or items of members on either side of a block.
            $query->whereNotIn('items.user_id', [$viewer->id, ...$viewer->blockedEitherWayIds()]);
        }

        if (filled($filters['q'] ?? null)) {
            $query->whereIn('items.id', $this->textMatches((string) $filters['q']));
        }

        if (isset($filters['category_id'])) {
            $category = Category::query()->find($filters['category_id']);
            $ids = $category?->parent_id === null
                ? Category::query()->where('parent_id', $filters['category_id'])->pluck('id')->push((int) $filters['category_id'])
                : collect([(int) $filters['category_id']]);
            $query->whereIn('items.category_id', $ids);
        }

        $sizeIds = $filters['size_value_ids'] ?? [];
        if (($filters['my_sizes'] ?? false) && $viewer !== null) {
            $sizeIds = [...$sizeIds, ...$viewer->sizes()->pluck('size_value_id')->all()];
        }
        if ($sizeIds !== []) {
            $query->whereIn('items.size_value_id', array_unique($sizeIds));
        }

        foreach (['audience' => 'audience', 'condition' => 'condition', 'deal_type' => 'deal_type', 'brand_ids' => 'brand_id'] as $key => $column) {
            if (! empty($filters[$key])) {
                $query->whereIn("items.{$column}", $filters[$key]);
            }
        }

        if ($filters['local_brands_only'] ?? false) {
            $query->whereIn('items.brand_id', Brand::query()->where('is_local', true)->select('id'));
        }

        if (! empty($filters['material_ids'])) {
            $query->whereHas('materials', fn (Builder $q) => $q->whereIn('materials.id', $filters['material_ids']));
        }

        if (! empty($filters['color_ids'])) {
            $query->whereHas('colors', fn (Builder $q) => $q->whereIn('colors.id', $filters['color_ids']));
        }

        if (isset($filters['price_min'])) {
            $query->where('items.price_minor', '>=', $filters['price_min']);
        }
        if (isset($filters['price_max'])) {
            $query->where('items.price_minor', '<=', $filters['price_max']);
        }

        if (isset($filters['city_id'])) {
            $query->where('items.city_id', $filters['city_id']);
        }

        if (($filters['delivery'] ?? null) === 'shipping') {
            $query->where('items.delivery_shipping', true);
        } elseif (($filters['delivery'] ?? null) === 'meetup') {
            $query->where('items.delivery_meetup', true);
        }

        if (isset($filters['lat'], $filters['lng'])) {
            $lat = (float) $filters['lat'];
            $lng = (float) $filters['lng'];
            $query->selectRaw('ST_Distance_Sphere(POINT(items.public_longitude, items.public_latitude), POINT(?, ?)) / 1000 AS distance_km', [$lng, $lat]);

            if (isset($filters['radius_km'])) {
                $radius = (float) $filters['radius_km'];
                $dLat = $radius / self::KM_PER_DEGREE;
                $dLng = $radius / (self::KM_PER_DEGREE * max(cos(deg2rad($lat)), 0.01));
                // Cheap bounding box first (uses the index), exact distance second.
                $query->whereBetween('items.public_latitude', [$lat - $dLat, $lat + $dLat])
                    ->whereBetween('items.public_longitude', [$lng - $dLng, $lng + $dLng])
                    ->whereRaw('ST_Distance_Sphere(POINT(items.public_longitude, items.public_latitude), POINT(?, ?)) <= ?', [$lng, $lat, $radius * 1000]);
            }
        }

        return $query;
    }

    /**
     * One page of results in the requested order.
     *
     * @param  array<string, mixed>  $filters
     * @return array{items: Collection<int, Item>, next_cursor: ?string}
     */
    public function page(array $filters, ItemSort $sort, int $perPage, ?string $cursor, ?User $viewer = null): array
    {
        $hasPoint = isset($filters['lat'], $filters['lng']);
        if ($sort === ItemSort::Nearest && ! $hasPoint) {
            $sort = ItemSort::Newest;
        }

        [$sortSql, $sortBindings] = $this->sortExpression($sort, $filters);
        $inner = $this->query($filters, $viewer)->selectRaw($sortSql.' AS sort_value', $sortBindings);
        $direction = $sort->ascending() ? 'asc' : 'desc';
        $comparator = $sort->ascending() ? '>' : '<';

        $outer = Item::query()->fromSub($inner->toBase(), 'items')->select('items.*');

        if ($cursor !== null) {
            [$value, $id] = $this->decodeCursor($cursor);
            $outer->where(function ($q) use ($value, $id, $comparator): void {
                $q->where('sort_value', $comparator, $value)
                    ->orWhere(fn ($tie) => $tie->where('sort_value', '=', $value)->where('id', $comparator, $id));
            });
        }

        $rows = $outer->orderBy('sort_value', $direction)->orderBy('id', $direction)->limit($perPage + 1)->get();
        $hasMore = $rows->count() > $perPage;
        $items = $rows->take($perPage)->values();
        $last = $items->last();

        return [
            'items' => $items,
            'next_cursor' => $hasMore && $last !== null ? $this->encodeCursor((float) $last->sort_value, (int) $last->id) : null,
        ];
    }

    /**
     * Distance for display: rounded up to the next half kilometre, so it can't be used to
     * pinpoint the item (it is already measured from the fuzzed point).
     */
    public static function displayDistance(?float $km): ?float
    {
        return $km === null ? null : max(0.5, ceil($km * 2) / 2);
    }

    /**
     * @param  array<string, mixed>  $filters
     * @return array{0: string, 1: list<float>}
     */
    private function sortExpression(ItemSort $sort, array $filters): array
    {
        return match ($sort) {
            ItemSort::Nearest => [
                'ST_Distance_Sphere(POINT(items.public_longitude, items.public_latitude), POINT(?, ?))',
                [(float) $filters['lng'], (float) $filters['lat']],
            ],
            ItemSort::Newest => ['UNIX_TIMESTAMP(items.published_at)', []],
            ItemSort::PriceAsc => ['COALESCE(items.price_minor, '.self::NO_PRICE_HIGH.')', []],
            ItemSort::PriceDesc => ['COALESCE(items.price_minor, -1)', []],
            ItemSort::Popular => ['(items.views_count + 3 * items.favorites_count)', []],
        };
    }

    /**
     * Item ids matching free text: the search engine (typo tolerant with Meilisearch) plus
     * brand and category names in either language.
     *
     * @return list<int>
     */
    private function textMatches(string $q): array
    {
        $q = trim($q);
        $engine = Item::search($q)->take(self::TEXT_MATCH_LIMIT)->keys()->map(fn ($id): int => (int) $id)->all();
        $like = addcslashes($q, '%_\\').'%';

        $byNames = Item::query()
            ->where('status', ItemStatus::Active->value)
            ->where(function (Builder $inner) use ($like): void {
                $inner->whereIn('brand_id', Brand::query()->where('name', 'like', $like)->orWhere('name_ar', 'like', $like)->select('id'))
                    ->orWhereIn('category_id', Category::query()->where('name_en', 'like', $like)->orWhere('name_ar', 'like', $like)->select('id'))
                    ->orWhereIn('category_id', Category::query()->whereIn('parent_id', Category::query()->where('name_en', 'like', $like)->orWhere('name_ar', 'like', $like)->select('id'))->select('id'));
            })
            ->limit(self::TEXT_MATCH_LIMIT)
            ->pluck('id')
            ->all();

        $ids = array_values(array_unique([...$engine, ...$byNames]));

        return $ids === [] ? [0] : $ids;
    }

    private function encodeCursor(float $value, int $id): string
    {
        return rtrim(strtr(base64_encode((string) json_encode(['v' => $value, 'id' => $id])), '+/', '-_'), '=');
    }

    /**
     * @return array{0: float, 1: int}
     */
    private function decodeCursor(string $cursor): array
    {
        $json = json_decode((string) base64_decode(strtr($cursor, '-_', '+/'), true), true);

        if (! is_array($json) || ! isset($json['v'], $json['id']) || ! is_numeric($json['v']) || ! is_int($json['id'])) {
            throw ValidationException::withMessages(['cursor' => __('messages.discovery.bad_cursor')]);
        }

        return [(float) $json['v'], $json['id']];
    }
}
