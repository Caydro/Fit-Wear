<?php

namespace Tests\Feature\Api\V1\Discovery;

use App\Models\Item;
use App\Models\SavedSearch;
use App\Models\User;
use App\Notifications\SavedSearchMatches;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Notification;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class FavoritesAndSavedSearchesTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    public function test_saving_and_unsaving_is_idempotent_and_counted(): void
    {
        $item = Item::factory()->active()->create();
        $this->actingAsMember();

        $this->postJson("/api/v1/items/{$item->ulid}/favorite")->assertOk()->assertJsonPath('data.favorites_count', 1);
        $this->postJson("/api/v1/items/{$item->ulid}/favorite")->assertOk()->assertJsonPath('data.favorites_count', 1);
        $this->getJson("/api/v1/items/{$item->ulid}")->assertJsonPath('data.is_favorite', true);
        $this->getJson('/api/v1/items')->assertJsonPath('data.0.is_favorite', true);
        $this->getJson('/api/v1/me/favorites')->assertJsonCount(1, 'data');

        $this->deleteJson("/api/v1/items/{$item->ulid}/favorite")->assertOk()->assertJsonPath('data.favorites_count', 0);
        $this->deleteJson("/api/v1/items/{$item->ulid}/favorite")->assertOk()->assertJsonPath('data.favorites_count', 0);
    }

    public function test_guests_see_no_favourite_flag_and_cannot_save(): void
    {
        $item = Item::factory()->active()->create();

        $this->getJson('/api/v1/items')->assertJsonPath('data.0.is_favorite', null);
        $this->postJson("/api/v1/items/{$item->ulid}/favorite")->assertUnauthorized();
    }

    public function test_drafts_and_own_items_cannot_be_saved(): void
    {
        $member = $this->actingAsMember();
        $draft = Item::factory()->draft()->create();
        $mine = Item::factory()->active()->for($member)->create();

        $this->postJson("/api/v1/items/{$draft->ulid}/favorite")->assertStatus(422);
        $this->postJson("/api/v1/items/{$mine->ulid}/favorite")->assertStatus(422);
    }

    public function test_sold_favourites_stay_visible_with_their_status(): void
    {
        $item = Item::factory()->active()->create();
        $this->actingAsMember();
        $this->postJson("/api/v1/items/{$item->ulid}/favorite");
        $item->update(['status' => 'sold']);
        $item->forceFill(['status' => 'sold'])->save();

        $this->getJson('/api/v1/me/favorites')->assertJsonPath('data.0.status', 'sold');
    }

    public function test_saved_searches_crud_and_ownership(): void
    {
        $this->actingAsMember();

        $id = $this->postJson('/api/v1/me/saved-searches', ['name' => 'Denim M', 'filters' => ['q' => 'denim', 'price_max' => 50000]])
            ->assertCreated()
            ->assertJsonPath('data.filters.q', 'denim')
            ->assertJsonPath('data.alert_enabled', true)
            ->json('data.id');

        $this->putJson("/api/v1/me/saved-searches/{$id}", ['alert_enabled' => false])->assertJsonPath('data.alert_enabled', false);
        $this->getJson('/api/v1/me/saved-searches')->assertJsonCount(1, 'data');

        $this->postJson('/api/v1/me/saved-searches', ['name' => 'Bad', 'filters' => ['price_min' => -5]])->assertStatus(422);

        $this->actingAsMember(User::factory()->create());
        $this->deleteJson("/api/v1/me/saved-searches/{$id}")->assertNotFound();
    }

    public function test_alerts_notify_once_about_new_matches_only(): void
    {
        Notification::fake();
        $member = User::factory()->create();
        $saved = $member->savedSearches()->create(['name' => 'Jackets', 'filters' => ['q' => 'jacket']]);
        $saved->forceFill(['last_checked_at' => now()->subHour()])->save();

        Item::factory()->active()->create(['title' => 'Old jacket', 'published_at' => now()->subDay()]);
        Item::factory()->active()->create(['title' => 'New jacket', 'published_at' => now()->subMinutes(10)]);
        Item::factory()->active()->create(['title' => 'New hoodie', 'published_at' => now()->subMinutes(10)]);

        $this->artisan('saved-searches:alert')->assertSuccessful();
        Notification::assertSentTo($member, SavedSearchMatches::class, fn ($n) => $n->toArray($member)['count'] === 1);

        Notification::fake();
        $this->artisan('saved-searches:alert')->assertSuccessful();
        Notification::assertNothingSent();
        $this->assertSame(1, SavedSearch::query()->count());
    }
}
