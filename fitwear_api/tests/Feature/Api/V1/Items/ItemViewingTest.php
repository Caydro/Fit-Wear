<?php

namespace Tests\Feature\Api\V1\Items;

use App\Models\Item;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class ItemViewingTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    public function test_anyone_can_open_a_live_listing_without_the_exact_location_or_seller_contact(): void
    {
        $item = Item::factory()->active()->create();

        $this->getJson("/api/v1/items/{$item->ulid}")
            ->assertOk()
            ->assertJsonPath('data.is_owner', false)
            ->assertJsonPath('data.location.latitude', 30.059)
            ->assertJsonMissingPath('data.location.exact_latitude')
            ->assertJsonMissingPath('data.missing_fields')
            ->assertJsonMissingPath('data.seller.phone')
            ->assertJsonMissingPath('data.seller.email')
            ->assertJsonPath('data.seller.is_phone_verified', true);
    }

    public function test_drafts_are_private_to_their_owner(): void
    {
        $item = Item::factory()->draft()->create();

        $this->getJson("/api/v1/items/{$item->ulid}")->assertForbidden();

        $this->actingAsMember($item->user);
        $this->getJson("/api/v1/items/{$item->ulid}")
            ->assertOk()
            ->assertJsonPath('data.location.exact_latitude', 30.0566)
            ->assertJsonStructure(['data' => ['missing_fields']]);
    }

    public function test_views_count_once_per_person_per_day_and_not_for_the_owner(): void
    {
        $item = Item::factory()->active()->create();

        $this->getJson("/api/v1/items/{$item->ulid}");
        $this->getJson("/api/v1/items/{$item->ulid}");
        $this->assertSame(1, $item->refresh()->views_count);

        $this->actingAsMember($item->user);
        $this->getJson("/api/v1/items/{$item->ulid}");
        $this->assertSame(1, $item->refresh()->views_count);
    }

    public function test_my_listings_are_grouped_by_status(): void
    {
        $seller = $this->actingAsMember(User::factory()->withVerifiedPhone()->create());
        Item::factory()->active()->count(2)->for($seller)->create();
        Item::factory()->draft()->for($seller)->create();
        Item::factory()->active()->create();

        $this->getJson('/api/v1/me/items')->assertOk()->assertJsonCount(2, 'data');
        $this->getJson('/api/v1/me/items?status=draft')->assertJsonCount(1, 'data')->assertJsonPath('data.0.status', 'draft');
        $this->getJson('/api/v1/me/items?status=closed')->assertJsonCount(0, 'data');
    }

    public function test_a_public_profile_shows_live_listings_only(): void
    {
        $seller = User::factory()->withVerifiedPhone()->create(['name' => 'Nour']);
        Item::factory()->active()->count(3)->for($seller)->create();
        Item::factory()->draft()->for($seller)->create();

        $this->getJson("/api/v1/users/{$seller->ulid}")
            ->assertOk()
            ->assertJsonPath('data.name', 'Nour')
            ->assertJsonPath('data.active_items_count', 3)
            ->assertJsonMissingPath('data.phone');
        $this->getJson("/api/v1/users/{$seller->ulid}/items?per_page=2")
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('meta.has_more', true);
    }

    public function test_fee_preview_shows_what_the_seller_receives(): void
    {
        $this->actingAsMember();

        // 500.00 EGP at 10% (min 10.00) + 14% VAT on the commission.
        $this->getJson('/api/v1/fees/preview?price_minor=50000')
            ->assertOk()
            ->assertJsonPath('data.commission_minor', 5000)
            ->assertJsonPath('data.commission_vat_minor', 700)
            ->assertJsonPath('data.seller_receives_minor', 44300);

        // The minimum commission applies to cheap items.
        $this->getJson('/api/v1/fees/preview?price_minor=5000')->assertJsonPath('data.commission_minor', 1000);
    }

    public function test_deleting_an_account_removes_its_listings(): void
    {
        $seller = User::factory()->withVerifiedPhone()->create();
        $item = Item::factory()->active()->for($seller)->create();
        $this->actingAsMember($seller);

        $this->deleteJson('/api/v1/me', ['confirm' => true, 'password' => 'password'])->assertOk();

        $this->assertSoftDeleted($item);
        $this->getJson("/api/v1/items/{$item->ulid}")->assertNotFound();
    }
}
