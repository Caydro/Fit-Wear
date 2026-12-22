<?php

namespace Tests\Feature\Api\V1\Deals;

use App\Enums\DealStatus;
use App\Enums\DealType;
use App\Enums\ItemStatus;
use App\Models\Deal;
use App\Models\Item;
use App\Models\User;
use App\Notifications\DealActivity;
use App\Services\Settings\AppSettings;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Notification;
use Illuminate\Testing\TestResponse;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class DealFlowTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    private function buyer(): User
    {
        return User::factory()->withVerifiedPhone()->create();
    }

    private function as(User $user): static
    {
        $this->actingAsMember($user);

        return $this;
    }

    public function test_offer_counter_accept_reserves_the_item_and_closes_competing_offers(): void
    {
        Notification::fake();
        $item = Item::factory()->active()->create(['negotiable' => true, 'price_minor' => 50000]);
        $seller = $item->user;
        $buyer = $this->buyer();
        $rival = $this->buyer();

        $dealId = $this->as($buyer)->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'offer', 'amount_minor' => 40000, 'message' => 'Would you take 400?'])
            ->assertCreated()
            ->assertJsonPath('data.status', 'pending')
            ->assertJsonPath('data.is_my_turn', false)
            ->assertJsonPath('data.actions', ['cancel'])
            ->json('data.id');
        Notification::assertSentTo($seller, DealActivity::class, fn (DealActivity $n) => $n->type === 'offer_received');

        $rivalId = $this->as($rival)->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->assertCreated()->json('data.id');

        $this->as($seller)->getJsonDeal($dealId)->assertJsonPath('data.actions', ['accept', 'decline', 'counter']);
        $this->as($seller)->postJson("/api/v1/deals/{$dealId}/counter", ['amount_minor' => 45000])
            ->assertOk()
            ->assertJsonPath('data.status', 'countered')
            ->assertJsonPath('data.amount.amount_minor', 45000);

        // Not the seller's turn any more.
        $this->postJson("/api/v1/deals/{$dealId}/accept")->assertStatus(409);

        $this->as($buyer)->postJson("/api/v1/deals/{$dealId}/accept")
            ->assertOk()
            ->assertJsonPath('data.status', 'accepted')
            ->assertJsonPath('data.actions', ['arrange', 'cancel']);

        $this->assertSame(ItemStatus::Reserved, $item->refresh()->status);
        $this->assertSame(DealStatus::Declined, Deal::query()->where('ulid', $rivalId)->value('status'));
        $this->getJson('/api/v1/items')->assertJsonCount(0, 'data');
        $this->getJson("/api/v1/deals/{$dealId}")->assertJsonPath('data.events.2.type', 'accepted');
    }

    public function test_an_exchange_with_a_top_up_completes_when_both_confirm_and_both_can_review(): void
    {
        $target = Item::factory()->active()->create(['deal_type' => DealType::Exchange, 'price_minor' => null]);
        $seller = $target->user;
        $buyer = $this->buyer();
        $mine = Item::factory()->active()->for($buyer)->count(2)->create();

        $dealId = $this->as($buyer)->postJson("/api/v1/items/{$target->ulid}/deals", [
            'kind' => 'exchange',
            'offered_item_ids' => $mine->pluck('ulid')->all(),
            'top_up_minor' => 5000,
            'top_up_payer' => 'buyer',
        ])->assertCreated()->assertJsonCount(2, 'data.offered_items')->json('data.id');

        $this->as($seller)->postJson("/api/v1/deals/{$dealId}/accept")->assertOk();
        $this->assertSame(ItemStatus::Reserved, $mine->first()->refresh()->status);

        $this->as($buyer)->postJson("/api/v1/deals/{$dealId}/arrange", ['delivery_method' => 'meetup', 'payment_method' => 'cash', 'note' => 'Saturday, City Stars gate 5'])
            ->assertOk()
            ->assertJsonPath('data.status', 'scheduled');

        $this->postJson("/api/v1/deals/{$dealId}/received")->assertOk()->assertJsonPath('data.status', 'scheduled');
        $this->as($seller)->postJson("/api/v1/deals/{$dealId}/received")
            ->assertOk()
            ->assertJsonPath('data.status', 'completed')
            ->assertJsonPath('data.actions', ['review']);

        $this->assertSame(ItemStatus::Exchanged, $target->refresh()->status);
        $this->assertSame(ItemStatus::Exchanged, $mine->last()->refresh()->status);
        $this->assertSame(1, $buyer->refresh()->profile->completed_deals_count);

        $this->postJson("/api/v1/deals/{$dealId}/review", ['rating' => 4, 'comment' => 'Smooth swap'])->assertCreated();
        $this->postJson("/api/v1/deals/{$dealId}/review", ['rating' => 4])->assertStatus(409);
        $this->as($buyer)->postJson("/api/v1/deals/{$dealId}/review", ['rating' => 5])->assertCreated();

        $this->assertEquals(4.0, $buyer->refresh()->profile->rating_avg);
        $this->getJson("/api/v1/users/{$buyer->ulid}/reviews")->assertJsonPath('data.0.comment', 'Smooth swap');
    }

    public function test_a_purchase_pays_cash_at_a_meetup_and_completes_on_receipt(): void
    {
        $item = Item::factory()->active()->create();
        $buyer = $this->buyer();

        $dealId = $this->as($buyer)->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])
            ->assertJsonPath('data.amount.amount_minor', 25000)
            ->json('data.id');
        $this->as($item->user)->postJson("/api/v1/deals/{$dealId}/accept")->assertOk();

        $this->as($buyer)->postJson("/api/v1/deals/{$dealId}/arrange", ['delivery_method' => 'meetup', 'payment_method' => 'in_app'])
            ->assertStatus(422)
            ->assertJsonValidationErrors('payment_method');
        $this->postJson("/api/v1/deals/{$dealId}/arrange", ['delivery_method' => 'shipping', 'payment_method' => 'cash'])
            ->assertStatus(422)
            ->assertJsonValidationErrors('delivery_method');
        $this->postJson("/api/v1/deals/{$dealId}/arrange", ['delivery_method' => 'meetup', 'payment_method' => 'cash'])->assertOk();

        // Only the buyer confirms receipt of a sale.
        $this->as($item->user)->postJson("/api/v1/deals/{$dealId}/received")->assertStatus(409);
        $this->as($buyer)->postJson("/api/v1/deals/{$dealId}/received")->assertJsonPath('data.status', 'completed');
        $this->assertSame(ItemStatus::Sold, $item->refresh()->status);
    }

    public function test_in_app_payment_waits_for_the_gateway_before_shipping(): void
    {
        app(AppSettings::class)->set('payments_enabled', true);
        $item = Item::factory()->active()->create(['delivery_shipping' => true, 'shipping_paid_by' => 'buyer']);
        $buyer = $this->buyer();
        $dealId = $this->as($buyer)->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->json('data.id');
        $this->as($item->user)->postJson("/api/v1/deals/{$dealId}/accept");

        $this->as($buyer)->postJson("/api/v1/deals/{$dealId}/arrange", ['delivery_method' => 'shipping', 'payment_method' => 'in_app'])
            ->assertOk()
            ->assertJsonPath('data.status', 'awaiting_payment');
        $this->as($item->user)->postJson("/api/v1/deals/{$dealId}/ship")->assertStatus(409);
    }

    public function test_guard_rails(): void
    {
        $item = Item::factory()->active()->create(['price_minor' => 30000]);
        $unverified = User::factory()->create();
        $buyer = $this->buyer();

        $this->as($item->user)->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->assertStatus(422);
        $this->as($unverified)->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->assertStatus(403);
        $this->as($buyer)->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'offer', 'amount_minor' => 100])
            ->assertStatus(422)->assertJsonValidationErrors('kind');
        $this->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'exchange', 'offered_item_ids' => []])->assertStatus(422);
        $this->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->assertCreated();
        $this->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->assertStatus(409);

        $negotiable = Item::factory()->active()->create(['negotiable' => true, 'price_minor' => 30000]);
        $this->postJson("/api/v1/items/{$negotiable->ulid}/deals", ['kind' => 'offer', 'amount_minor' => 40000])
            ->assertStatus(422)->assertJsonValidationErrors('amount_minor');

        $stranger = $this->buyer();
        $dealId = Deal::query()->value('ulid');
        $this->as($stranger)->getJson("/api/v1/deals/{$dealId}")->assertNotFound();
        $this->postJson("/api/v1/deals/{$dealId}/accept")->assertNotFound();
    }

    public function test_blocked_members_cannot_deal(): void
    {
        $item = Item::factory()->active()->create();
        $buyer = $this->buyer();
        DB::table('user_blocks')->insert(['blocker_id' => $item->user_id, 'blocked_id' => $buyer->id, 'created_at' => now()]);

        $this->as($buyer)->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->assertStatus(403);
        $this->getJson('/api/v1/items')->assertJsonCount(0, 'data');
    }

    public function test_cancelling_an_agreed_deal_puts_the_item_back_on_sale(): void
    {
        $item = Item::factory()->active()->create();
        $buyer = $this->buyer();
        $dealId = $this->as($buyer)->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->json('data.id');
        $this->as($item->user)->postJson("/api/v1/deals/{$dealId}/accept");

        $this->postJson("/api/v1/deals/{$dealId}/cancel", ['reason' => 'Sold it in the shop'])
            ->assertOk()
            ->assertJsonPath('data.status', 'cancelled')
            ->assertJsonPath('data.actions', []);
        $this->assertSame(ItemStatus::Active, $item->refresh()->status);
    }

    public function test_the_buyer_can_withdraw_but_the_seller_can_only_decline_while_negotiating(): void
    {
        $item = Item::factory()->active()->create();
        $buyer = $this->buyer();
        $dealId = $this->as($buyer)->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->json('data.id');

        $this->as($item->user)->postJson("/api/v1/deals/{$dealId}/cancel")->assertStatus(409);
        $this->as($buyer)->postJson("/api/v1/deals/{$dealId}/cancel")->assertJsonPath('data.status', 'cancelled');
    }

    public function test_the_scheduler_expires_stale_offers_and_auto_confirms_exchanges(): void
    {
        $item = Item::factory()->active()->create();
        $buyer = $this->buyer();
        $staleId = $this->as($buyer)->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->json('data.id');

        $target = Item::factory()->active()->create(['deal_type' => DealType::Exchange, 'price_minor' => null]);
        $mine = Item::factory()->active()->for($buyer)->create();
        $swapId = $this->postJson("/api/v1/items/{$target->ulid}/deals", ['kind' => 'exchange', 'offered_item_ids' => [$mine->ulid]])->json('data.id');
        $this->as($target->user)->postJson("/api/v1/deals/{$swapId}/accept");
        $this->as($buyer)->postJson("/api/v1/deals/{$swapId}/arrange", ['delivery_method' => 'meetup']);
        $this->postJson("/api/v1/deals/{$swapId}/received");

        $this->travel(4)->days();
        $this->artisan('deals:process')->assertSuccessful();

        $this->assertSame(DealStatus::Expired, Deal::query()->where('ulid', $staleId)->value('status'));
        $this->assertSame(DealStatus::Completed, Deal::query()->where('ulid', $swapId)->value('status'));
        $this->assertSame(ItemStatus::Exchanged, $target->refresh()->status);
    }

    public function test_my_deals_list_filters_by_role_and_state(): void
    {
        $item = Item::factory()->active()->create();
        $buyer = $this->buyer();
        $this->as($buyer)->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase']);

        $this->getJson('/api/v1/deals?role=buying&state=open')->assertJsonCount(1, 'data');
        $this->getJson('/api/v1/deals?role=selling')->assertJsonCount(0, 'data');
        $this->as($item->user)->getJson('/api/v1/deals?role=selling')->assertJsonCount(1, 'data')->assertJsonPath('data.0.is_my_turn', true);
    }

    private function getJsonDeal(string $id): TestResponse
    {
        return $this->getJson("/api/v1/deals/{$id}");
    }
}
