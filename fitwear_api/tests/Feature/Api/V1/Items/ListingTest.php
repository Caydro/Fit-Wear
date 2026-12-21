<?php

namespace Tests\Feature\Api\V1\Items;

use App\Enums\ItemStatus;
use App\Models\Category;
use App\Models\Item;
use App\Models\SizeValue;
use App\Models\User;
use App\Services\Geo\NearestCityResolver;
use App\Services\Legal\ConsentService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class ListingTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
    }

    private function seller(): User
    {
        $user = User::factory()->withVerifiedPhone()->create();
        app(ConsentService::class)->accept($user, [['slug' => 'terms', 'version' => 1], ['slug' => 'privacy', 'version' => 1]], null);

        return $this->actingAsMember($user);
    }

    /**
     * @return array<string, mixed>
     */
    private function completeFields(): array
    {
        return [
            'title' => 'Blue denim jacket',
            'category_id' => Category::query()->where('slug', 'denim-jackets')->value('id'),
            'audience' => 'men',
            'condition' => 'good',
            'size_value_id' => SizeValue::query()->where('value', 'L')->value('id'),
            'deal_type' => 'exchange_or_sell',
            'price_minor' => 45000,
            'latitude' => 30.0566,
            'longitude' => 31.3301,
            'area' => 'Nasr City',
            'delivery_meetup' => true,
        ];
    }

    private function photo(string $itemId): void
    {
        $this->post("/api/v1/items/{$itemId}/photos", ['photo' => UploadedFile::fake()->image('p.jpg', 1200, 1500)], ['Accept' => 'application/json'])
            ->assertCreated();
    }

    public function test_listing_requires_sign_in(): void
    {
        $this->postJson('/api/v1/items', [])->assertUnauthorized();
    }

    public function test_a_draft_starts_empty_and_reports_what_is_missing(): void
    {
        $this->seller();

        $response = $this->postJson('/api/v1/items', ['title' => 'Blue jacket'], ['Idempotency-Key' => 'k1'])
            ->assertCreated()
            ->assertJsonPath('data.status', 'draft')
            ->assertJsonPath('data.is_owner', true);

        $missing = array_keys($response->json('data.missing_fields'));
        $this->assertContains('photos', $missing);
        $this->assertContains('category_id', $missing);
        $this->assertNotContains('title', $missing);
    }

    public function test_the_same_idempotency_key_creates_one_draft(): void
    {
        $this->seller();

        $first = $this->postJson('/api/v1/items', ['title' => 'Blue jacket'], ['Idempotency-Key' => 'same'])->json('data.id');
        $second = $this->postJson('/api/v1/items', ['title' => 'Blue jacket'], ['Idempotency-Key' => 'same'])->json('data.id');

        $this->assertSame($first, $second);
        $this->assertSame(1, Item::query()->count());
    }

    public function test_a_complete_draft_publishes_with_a_fuzzed_public_location(): void
    {
        $this->seller();
        $id = $this->postJson('/api/v1/items', $this->completeFields())->json('data.id');
        $this->photo($id);

        $response = $this->postJson("/api/v1/items/{$id}/publish")
            ->assertOk()
            ->assertJsonPath('data.status', 'active')
            ->assertJsonPath('data.location.city', 'Cairo');

        $item = Item::query()->where('ulid', $id)->firstOrFail();
        $this->assertNotNull($item->published_at);
        $distanceKm = NearestCityResolver::distanceKm(30.0566, 31.3301, $response->json('data.location.latitude'), $response->json('data.location.longitude'));
        $this->assertGreaterThanOrEqual(0.29, $distanceKm);
        $this->assertLessThanOrEqual(0.51, $distanceKm);
    }

    public function test_publishing_an_incomplete_listing_lists_every_missing_field(): void
    {
        $this->seller();
        $id = $this->postJson('/api/v1/items', ['title' => 'Blue jacket', 'deal_type' => 'sell'])->json('data.id');

        $this->postJson("/api/v1/items/{$id}/publish")
            ->assertStatus(422)
            ->assertJsonValidationErrors(['photos', 'category_id', 'audience', 'condition', 'price_minor', 'location']);
    }

    public function test_size_and_audience_must_fit_the_category(): void
    {
        $this->seller();
        $shoeSize = SizeValue::query()->whereHas('sizeSystem', fn ($q) => $q->where('code', 'shoe_eu'))->value('id');
        $id = $this->postJson('/api/v1/items', [...$this->completeFields(), 'size_value_id' => $shoeSize, 'category_id' => Category::query()->where('slug', 'heels')->value('id')])->json('data.id');
        $this->photo($id);

        // Heels are women-only, and a shoe size is fine for heels.
        $this->postJson("/api/v1/items/{$id}/publish")->assertStatus(422)->assertJsonValidationErrors(['audience'])->assertJsonMissingValidationErrors(['size_value_id']);

        $this->putJson("/api/v1/items/{$id}", ['audience' => 'women', 'category_id' => Category::query()->where('slug', 'jeans')->value('id')]);
        $this->postJson("/api/v1/items/{$id}/publish")->assertStatus(422)->assertJsonValidationErrors(['size_value_id']);
    }

    public function test_publishing_needs_a_verified_phone(): void
    {
        $this->actingAsMember(User::factory()->create());
        $item = Item::factory()->draft()->for(User::query()->first())->create();

        $this->postJson("/api/v1/items/{$item->ulid}/publish")
            ->assertForbidden()
            ->assertJsonPath('code', 'phone_unverified');
    }

    public function test_new_accounts_have_a_daily_publishing_limit(): void
    {
        $seller = $this->seller();
        Item::factory()->count(5)->active()->for($seller)->create();
        $id = $this->postJson('/api/v1/items', $this->completeFields())->json('data.id');
        $this->photo($id);

        $this->postJson("/api/v1/items/{$id}/publish")->assertStatus(429)->assertHeader('Retry-After');
    }

    public function test_give_away_and_exchange_listings_drop_the_price(): void
    {
        $this->seller();

        $this->postJson('/api/v1/items', ['deal_type' => 'give_away', 'price_minor' => 1000, 'negotiable' => true])
            ->assertJsonPath('data.price', null)
            ->assertJsonPath('data.negotiable', false);
    }

    public function test_editing_a_live_listing_cannot_make_it_incomplete(): void
    {
        $seller = $this->seller();
        $id = $this->postJson('/api/v1/items', $this->completeFields())->json('data.id');
        $this->photo($id);
        $this->postJson("/api/v1/items/{$id}/publish")->assertOk();

        $this->putJson("/api/v1/items/{$id}", ['title' => 'Better title'])->assertOk()->assertJsonPath('data.title', 'Better title');
        $this->putJson("/api/v1/items/{$id}", ['condition' => null])->assertStatus(422);

        $this->assertSame('good', $seller->items()->first()->condition->value);
    }

    public function test_photos_are_capped_reordered_and_the_last_one_kept_on_live_listings(): void
    {
        $this->seller();
        $id = $this->postJson('/api/v1/items', $this->completeFields())->json('data.id');
        $this->photo($id);
        $this->photo($id);
        $item = Item::query()->where('ulid', $id)->firstOrFail();
        [$a, $b] = $item->getMedia('photos')->pluck('id')->all();

        $this->putJson("/api/v1/items/{$id}/photos/order", ['ids' => [$b, $a]])->assertOk()->assertJsonPath('data.0.id', $b);
        $this->putJson("/api/v1/items/{$id}/photos/order", ['ids' => [$b]])->assertStatus(422);

        $this->postJson("/api/v1/items/{$id}/publish")->assertOk();
        $this->deleteJson("/api/v1/items/{$id}/photos/{$a}")->assertOk();
        $this->deleteJson("/api/v1/items/{$id}/photos/{$b}")->assertStatus(422);
    }

    public function test_photos_are_limited_to_ten(): void
    {
        $this->seller();
        $id = $this->postJson('/api/v1/items', [])->json('data.id');
        $item = Item::query()->where('ulid', $id)->firstOrFail();
        foreach (range(1, Item::MAX_PHOTOS) as $n) {
            $item->addMedia(UploadedFile::fake()->image("p{$n}.jpg", 400, 500))->toMediaCollection('photos');
        }

        $this->post("/api/v1/items/{$id}/photos", ['photo' => UploadedFile::fake()->image('extra.jpg', 1200, 1500)], ['Accept' => 'application/json'])
            ->assertStatus(422)
            ->assertJsonValidationErrors('photo');
    }

    public function test_pausing_and_resuming(): void
    {
        $seller = $this->seller();
        $item = Item::factory()->active()->for($seller)->create();
        $item->addMedia(UploadedFile::fake()->image('p.jpg', 400, 500))->toMediaCollection('photos');

        $this->patchJson("/api/v1/items/{$item->ulid}/status", ['status' => 'paused'])->assertOk()->assertJsonPath('data.status', 'paused');
        $this->patchJson("/api/v1/items/{$item->ulid}/status", ['status' => 'active'])->assertOk()->assertJsonPath('data.status', 'active');
        $this->patchJson("/api/v1/items/{$item->ulid}/status", ['status' => 'sold'])->assertStatus(422);
    }

    public function test_only_the_owner_can_edit_or_delete(): void
    {
        $item = Item::factory()->active()->create();
        $this->seller();

        $this->putJson("/api/v1/items/{$item->ulid}", ['title' => 'Mine now'])->assertForbidden();
        $this->deleteJson("/api/v1/items/{$item->ulid}")->assertForbidden();
        $this->post("/api/v1/items/{$item->ulid}/photos", ['photo' => UploadedFile::fake()->image('p.jpg', 1200, 1500)], ['Accept' => 'application/json'])->assertForbidden();
    }

    public function test_deleting_a_listing(): void
    {
        $seller = $this->seller();
        $item = Item::factory()->active()->for($seller)->create();

        $this->deleteJson("/api/v1/items/{$item->ulid}")->assertOk();
        $this->assertSoftDeleted($item);

        $reserved = Item::factory()->for($seller)->create(['status' => ItemStatus::Reserved]);
        $this->deleteJson("/api/v1/items/{$reserved->ulid}")->assertForbidden();
    }
}
