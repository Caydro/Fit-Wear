<?php

namespace Tests\Feature\Api\V1\Lookups;

use App\Models\Brand;
use App\Models\Category;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class LookupsTest extends TestCase
{
    use RefreshDatabase;

    public function test_categories_are_a_localized_two_level_tree_with_size_systems(): void
    {
        $response = $this->withHeader('Accept-Language', 'ar')->getJson('/api/v1/categories')->assertOk();

        $shoes = collect($response->json('data'))->firstWhere('slug', 'shoes');
        $this->assertSame('أحذية', $shoes['name']);
        $this->assertSame(['shoe_eu'], collect($shoes['children'])->firstWhere('slug', 'sneakers')['size_systems']);

        $jeans = collect(collect($response->json('data'))->firstWhere('slug', 'bottoms')['children'])->firstWhere('slug', 'jeans');
        $this->assertContains('waist_length', $jeans['size_systems']);
    }

    public function test_underwear_and_socks_are_not_listable_categories(): void
    {
        $slugs = collect($this->getJson('/api/v1/categories')->json('data'))
            ->flatMap(fn (array $parent): array => [$parent['slug'], ...array_column($parent['children'], 'slug')]);

        $this->assertEmpty($slugs->filter(fn (string $slug): bool => str_contains($slug, 'underwear') || str_contains($slug, 'sock')));
    }

    public function test_inactive_categories_are_hidden_and_the_cache_is_flushed_on_change(): void
    {
        $this->getJson('/api/v1/categories')->assertJsonFragment(['slug' => 'heels']);

        Category::query()->where('slug', 'heels')->update(['is_active' => false]);
        Category::query()->where('slug', 'heels')->first()->touch();

        $this->getJson('/api/v1/categories')->assertJsonMissing(['slug' => 'heels']);
    }

    public function test_size_systems_include_values_and_shoe_conversions(): void
    {
        $systems = collect($this->getJson('/api/v1/size-systems')->assertOk()->json('data'));

        $shoe = collect($systems->firstWhere('code', 'shoe_eu')['values'])->firstWhere('value', '40');
        $this->assertSame(6.5, $shoe['conversions']['uk']);
        $this->assertCount(11, $systems->firstWhere('code', 'letter')['values']);
    }

    public function test_simple_lookups_are_available(): void
    {
        $this->getJson('/api/v1/materials')->assertOk()->assertJsonFragment(['slug' => 'cotton']);
        $this->getJson('/api/v1/colors')->assertOk()->assertJsonFragment(['slug' => 'black', 'hex' => '#000000']);
        $this->getJson('/api/v1/tags')->assertOk()->assertJsonFragment(['slug' => 'modest', 'group' => 'style']);
        $this->withHeader('Accept-Language', 'ar')->getJson('/api/v1/cities')->assertOk()->assertJsonFragment(['name' => 'القاهرة']);
    }

    public function test_brands_are_searchable_filterable_and_cursor_paginated(): void
    {
        Brand::factory()->local()->create(['name' => 'Nile Threads', 'slug' => 'nile-threads']);

        $this->getJson('/api/v1/brands?search=Ni')
            ->assertOk()
            ->assertJsonFragment(['name' => 'Nike'])
            ->assertJsonFragment(['name' => 'Nile Threads'])
            ->assertJsonMissing(['name' => 'Adidas']);

        $this->getJson('/api/v1/brands?local_only=1')
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.is_local', true);

        $first = $this->getJson('/api/v1/brands?per_page=10')->assertJsonCount(10, 'data')->assertJsonPath('meta.has_more', true);
        $second = $this->getJson('/api/v1/brands?per_page=10&cursor='.$first->json('meta.next_cursor'))->assertJsonCount(10, 'data');

        $this->assertEmpty(array_intersect(array_column($first->json('data'), 'id'), array_column($second->json('data'), 'id')));
    }

    public function test_brand_search_treats_wildcards_as_text(): void
    {
        $this->getJson('/api/v1/brands?search=%25')->assertOk()->assertJsonCount(0, 'data');
        $this->getJson('/api/v1/brands?per_page=500')->assertStatus(422)->assertJsonValidationErrors('per_page');
    }
}
