<?php

namespace Tests\Feature\Api\V1;

use App\Models\City;
use App\Models\Deal;
use App\Models\Item;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

/**
 * Lazy loading only shows up from the second record on, so every list is read with several.
 */
class ListsWithManyRecordsTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    private function memberInCairo(): User
    {
        $user = User::factory()->withVerifiedPhone()->create();
        $user->profile()->updateOrCreate([], ['city_id' => City::query()->where('slug', 'cairo')->value('id')]);

        return $user;
    }

    public function test_deals_chats_and_blocks_list_several_members_with_their_city(): void
    {
        $me = $this->memberInCairo();
        $this->actingAsMember($me);
        foreach (range(1, 3) as $i) {
            $item = Item::factory()->active()->create(['user_id' => $this->memberInCairo()->id]);
            $chat = $this->postJson("/api/v1/items/{$item->ulid}/conversation")->assertOk()->json('data.id');
            $this->postJson("/api/v1/conversations/{$chat}/messages", ['body' => "Hello {$i}"])->assertCreated();
            $this->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->assertSuccessful();
        }

        $this->getJson('/api/v1/deals?role=buying&state=open')->assertOk()->assertJsonCount(3, 'data')->assertJsonPath('data.0.other_party.city', 'Cairo');
        $this->getJson('/api/v1/conversations')->assertOk()->assertJsonCount(3, 'data')->assertJsonPath('data.0.other_party.city', 'Cairo');

        foreach (Deal::query()->with('seller')->limit(2)->get() as $deal) {
            $this->postJson("/api/v1/users/{$deal->seller->ulid}/block")->assertOk();
        }
        $this->getJson('/api/v1/me/blocks')->assertOk()->assertJsonCount(2, 'data');
    }

    public function test_item_lists_with_several_items(): void
    {
        $seller = $this->memberInCairo();
        $me = $this->memberInCairo();
        $items = Item::factory()->active()->count(3)->create(['user_id' => $seller->id]);
        Item::factory()->active()->count(2)->create(['user_id' => $me->id]);
        $this->actingAsMember($me);
        $items->each(fn (Item $item) => $this->postJson("/api/v1/items/{$item->ulid}/favorite")->assertSuccessful());

        $this->getJson('/api/v1/items')->assertOk();
        $this->getJson('/api/v1/items/map?bbox=29,30,31,32')->assertOk();
        $this->getJson("/api/v1/items/{$items[0]->ulid}/similar")->assertOk();
        $this->getJson("/api/v1/users/{$seller->ulid}/items")->assertOk()->assertJsonCount(3, 'data');
        $this->getJson('/api/v1/me/items')->assertOk()->assertJsonCount(2, 'data');
        $this->getJson('/api/v1/me/favorites')->assertOk()->assertJsonCount(3, 'data');
    }
}
