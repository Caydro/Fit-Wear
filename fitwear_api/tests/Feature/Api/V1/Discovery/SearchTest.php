<?php

namespace Tests\Feature\Api\V1\Discovery;

use App\Enums\DealType;
use App\Models\Brand;
use App\Models\Category;
use App\Models\Item;
use App\Models\SizeValue;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class SearchTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    /** Downtown Cairo, the searcher's position. */
    private const HERE = ['lat' => 30.0444, 'lng' => 31.2357];

    /**
     * @param  array<string, mixed>  $attributes
     */
    private function item(array $attributes = [], ?float $lat = null, ?float $lng = null): Item
    {
        $lat ??= self::HERE['lat'];
        $lng ??= self::HERE['lng'];

        return Item::factory()->active()->create([
            'exact_latitude' => $lat,
            'exact_longitude' => $lng,
            'public_latitude' => $lat,
            'public_longitude' => $lng,
            ...$attributes,
        ]);
    }

    public function test_only_live_items_are_listed(): void
    {
        $live = $this->item();
        Item::factory()->draft()->create();
        Item::factory()->create(['status' => 'paused']);

        $this->getJson('/api/v1/items')->assertOk()->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $live->ulid);
    }

    public function test_nearby_filters_by_radius_and_sorts_by_distance(): void
    {
        $near = $this->item(['title' => 'Near'], 30.0500, 31.2400);      // < 1 km
        $mid = $this->item(['title' => 'Mid'], 30.0800, 31.2400);        // ~4 km
        $this->item(['title' => 'Alexandria'], 31.2001, 29.9187);        // ~180 km

        $response = $this->getJson('/api/v1/items?'.http_build_query([...self::HERE, 'radius_km' => 10, 'sort' => 'nearest']))
            ->assertOk()
            ->assertJsonCount(2, 'data');

        $this->assertSame([$near->ulid, $mid->ulid], array_column($response->json('data'), 'id'));
        $this->assertEquals(1.0, $response->json('data.0.distance_km'), 'distance is rounded up to the half km');
    }

    public function test_distance_never_reveals_sub_half_kilometre_precision(): void
    {
        $this->item([], self::HERE['lat'] + 0.0001, self::HERE['lng']);

        $this->getJson('/api/v1/items?'.http_build_query(self::HERE))->assertJsonPath('data.0.distance_km', 0.5);
    }

    public function test_filters_combine(): void
    {
        $m = SizeValue::query()->where('value', 'M')->value('id');
        $l = SizeValue::query()->where('value', 'L')->value('id');
        $jeans = Category::query()->where('slug', 'jeans')->value('id');
        $bottoms = Category::query()->where('slug', 'bottoms')->value('id');
        $localBrand = Brand::factory()->local()->create();

        $match = $this->item(['size_value_id' => $m, 'category_id' => $jeans, 'audience' => 'women', 'condition' => 'good', 'price_minor' => 30000, 'brand_id' => $localBrand->id, 'delivery_shipping' => true, 'shipping_paid_by' => 'buyer']);
        $this->item(['size_value_id' => $l, 'category_id' => $jeans, 'audience' => 'women', 'condition' => 'good', 'price_minor' => 30000]);
        $this->item(['size_value_id' => $m, 'category_id' => $jeans, 'audience' => 'men', 'condition' => 'good', 'price_minor' => 30000]);
        $this->item(['size_value_id' => $m, 'category_id' => $jeans, 'audience' => 'women', 'condition' => 'good', 'price_minor' => 90000]);

        $query = http_build_query([
            'category_id' => $bottoms,            // a parent category includes its types
            'size_value_ids' => [$m],
            'audience' => ['women'],
            'condition' => ['good', 'like_new'],
            'price_min' => 10000,
            'price_max' => 50000,
            'local_brands_only' => 1,
            'delivery' => 'shipping',
        ]);

        $this->getJson("/api/v1/items?{$query}")->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $match->ulid);
        $this->getJson("/api/v1/items/count?{$query}")->assertJsonPath('data.count', 1);
    }

    public function test_deal_type_and_colour_filters(): void
    {
        $exchange = $this->item(['deal_type' => DealType::Exchange, 'price_minor' => null]);
        $exchange->colors()->sync([1]);
        $this->item(['deal_type' => DealType::Sell]);

        $this->getJson('/api/v1/items?'.http_build_query(['deal_type' => ['exchange'], 'color_ids' => [1]]))
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $exchange->ulid);
    }

    public function test_text_search_matches_titles_brands_and_categories_in_both_languages(): void
    {
        $byTitle = $this->item(['title' => 'Vintage leather jacket']);
        $byBrand = $this->item(['title' => 'Running top', 'brand_id' => Brand::query()->where('name', 'Nike')->value('id')]);
        $byCategory = $this->item(['title' => 'Blue one', 'category_id' => Category::query()->where('slug', 'sneakers')->value('id')]);
        $this->item(['title' => 'Something else']);

        $this->getJson('/api/v1/items?q=leather')->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $byTitle->ulid);
        $this->getJson('/api/v1/items?q=nik')->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $byBrand->ulid);
        $this->getJson('/api/v1/items?q='.urlencode('سنيك'))->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $byCategory->ulid);
    }

    public function test_price_sorts_keep_items_without_a_price_last(): void
    {
        $cheap = $this->item(['price_minor' => 10000]);
        $dear = $this->item(['price_minor' => 90000]);
        $swap = $this->item(['deal_type' => DealType::Exchange, 'price_minor' => null]);

        $asc = array_column($this->getJson('/api/v1/items?sort=price_asc')->json('data'), 'id');
        $desc = array_column($this->getJson('/api/v1/items?sort=price_desc')->json('data'), 'id');

        $this->assertSame([$cheap->ulid, $dear->ulid, $swap->ulid], $asc);
        $this->assertSame([$dear->ulid, $cheap->ulid, $swap->ulid], $desc);
    }

    public function test_cursor_pages_cover_every_item_exactly_once_for_every_sort(): void
    {
        foreach (range(1, 7) as $i) {
            $this->item(['price_minor' => 10000 * ($i % 3 + 1), 'views_count' => $i % 2, 'published_at' => now()->subMinutes($i % 4)], self::HERE['lat'] + $i * 0.001, self::HERE['lng']);
        }

        foreach (['nearest', 'newest', 'price_asc', 'price_desc', 'popular'] as $sort) {
            $seen = [];
            $cursor = null;
            do {
                $response = $this->getJson('/api/v1/items?'.http_build_query([...self::HERE, 'sort' => $sort, 'per_page' => 3, 'cursor' => $cursor]))->assertOk();
                $seen = [...$seen, ...array_column($response->json('data'), 'id')];
                $cursor = $response->json('meta.next_cursor');
            } while ($cursor !== null);

            $this->assertCount(7, $seen, "sort {$sort}");
            $this->assertCount(7, array_unique($seen), "sort {$sort} repeated an item");
        }
    }

    public function test_a_tampered_cursor_is_a_validation_error(): void
    {
        $this->getJson('/api/v1/items?cursor=not-a-cursor')->assertStatus(422)->assertJsonValidationErrors('cursor');
    }

    public function test_members_do_not_see_their_own_items_and_can_filter_by_their_sizes(): void
    {
        $member = User::factory()->create();
        $m = SizeValue::query()->where('value', 'M')->value('id');
        $member->sizes()->create(['size_value_id' => $m, 'audience' => 'women']);
        $this->item(['user_id' => $member->id]);
        $fits = $this->item(['size_value_id' => $m]);
        $this->item(['size_value_id' => SizeValue::query()->where('value', 'XL')->value('id')]);
        $this->actingAsMember($member);

        $this->getJson('/api/v1/items')->assertJsonCount(2, 'data');
        $this->getJson('/api/v1/items?my_sizes=1')->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $fits->ulid);
    }

    public function test_the_map_returns_public_points_inside_the_box(): void
    {
        $inside = $this->item([], 30.05, 31.24);
        $this->item([], 31.20, 29.92);

        $this->getJson('/api/v1/items/map?bbox=30.0,31.2,30.1,31.3')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $inside->ulid)
            ->assertJsonMissingPath('data.0.exact_latitude');
        $this->getJson('/api/v1/items/map?bbox=nonsense')->assertStatus(422);
    }

    public function test_similar_items_share_the_type_and_exclude_the_item(): void
    {
        $item = $this->item();
        $same = $this->item([], 30.05, 31.24);
        $this->item(['category_id' => Category::query()->where('slug', 'jeans')->value('id')]);

        $this->getJson("/api/v1/items/{$item->ulid}/similar")
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $same->ulid);
    }

    public function test_suggestions_return_types_and_brands(): void
    {
        $this->getJson('/api/v1/search/suggestions?q=Je')
            ->assertOk()
            ->assertJsonFragment(['type' => 'category', 'label' => 'Jeans']);
        $this->getJson('/api/v1/search/suggestions?q=Za')->assertJsonFragment(['type' => 'brand', 'label' => 'Zara']);
    }
}
