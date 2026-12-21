<?php

namespace Tests\Feature\Api\V1\Chat;

use App\Models\Item;
use App\Models\User;
use App\Notifications\NewMessage;
use App\Services\Chat\ContactMasker;
use Illuminate\Broadcasting\BroadcastManager;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Facades\Storage;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class ChatTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    /**
     * @return array{0: Item, 1: User, 2: string}
     */
    private function openChat(): array
    {
        $item = Item::factory()->active()->create();
        $buyer = User::factory()->withVerifiedPhone()->create();
        $this->actingAsMember($buyer);
        $id = $this->postJson("/api/v1/items/{$item->ulid}/conversation")->assertOk()->json('data.id');

        return [$item, $buyer, $id];
    }

    public function test_contact_details_stay_hidden_until_a_deal_is_accepted(): void
    {
        Notification::fake();
        [$item, $buyer, $id] = $this->openChat();

        $this->postJson("/api/v1/conversations/{$id}/messages", ['body' => 'Call me on 0100 123 4567 or see www.example.com'])
            ->assertCreated()
            ->assertJsonPath('data.body', 'Call me on '.ContactMasker::MASK.' or see '.ContactMasker::MASK);
        Notification::assertSentTo($item->user, NewMessage::class);

        $dealId = $this->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->json('data.id');
        $this->actingAsMember($item->user);
        $this->postJson("/api/v1/deals/{$dealId}/accept")->assertOk();

        $this->getJson("/api/v1/conversations/{$id}/messages")
            ->assertOk()
            ->assertJsonFragment(['body' => 'Call me on 0100 123 4567 or see www.example.com']);
    }

    public function test_masking_covers_arabic_digits_and_emails_but_not_prices(): void
    {
        $masker = new ContactMasker;

        $this->assertSame('رقمي '.ContactMasker::MASK, $masker->mask('رقمي ٠١٠٠١٢٣٤٥٦٧'));
        $this->assertSame('mail '.ContactMasker::MASK, $masker->mask('mail me@site.org'));
        $this->assertSame('Would you take 350?', $masker->mask('Would you take 350?'));
    }

    public function test_deal_cards_appear_in_the_chat_with_the_terms_at_that_moment(): void
    {
        [$item, , $id] = $this->openChat();
        $item->update(['negotiable' => true]);
        $this->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'offer', 'amount_minor' => 20000]);

        $this->getJson("/api/v1/conversations/{$id}")->assertJsonPath('data.open_deal.status', 'pending');
        $this->getJson("/api/v1/conversations/{$id}/messages")
            ->assertJsonPath('data.0.type', 'deal')
            ->assertJsonPath('data.0.deal.event', 'offer_received')
            ->assertJsonPath('data.0.deal.amount_minor', 20000);
    }

    public function test_unread_counts_and_read_receipts(): void
    {
        [$item, , $id] = $this->openChat();
        $this->postJson("/api/v1/conversations/{$id}/messages", ['body' => 'Hi, is it still available?']);
        $this->postJson("/api/v1/conversations/{$id}/messages", ['body' => 'I can pick it up today']);

        $this->actingAsMember($item->user);
        $this->getJson('/api/v1/conversations')->assertJsonPath('data.0.unread_count', 2)->assertJsonPath('data.0.my_role', 'seller');
        $this->getJson('/api/v1/conversations/unread')->assertJsonPath('data.unread', 2);

        $this->postJson("/api/v1/conversations/{$id}/read")->assertOk();
        $this->getJson('/api/v1/conversations/unread')->assertJsonPath('data.unread', 0);
    }

    public function test_photos_and_paging_older_messages(): void
    {
        Storage::fake('public');
        [, , $id] = $this->openChat();

        $this->post("/api/v1/conversations/{$id}/messages", ['photo' => UploadedFile::fake()->image('stain.jpg', 800, 600)], ['Accept' => 'application/json'])
            ->assertCreated()
            ->assertJsonPath('data.type', 'photo');
        foreach (range(1, 3) as $i) {
            $this->postJson("/api/v1/conversations/{$id}/messages", ['body' => "Message {$i}"]);
        }

        $first = $this->getJson("/api/v1/conversations/{$id}/messages?per_page=2")->assertJsonCount(2, 'data')->assertJsonPath('meta.has_more', true);
        $this->getJson("/api/v1/conversations/{$id}/messages?per_page=2&before=".$first->json('meta.next_cursor'))
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.1.type', 'photo');
    }

    public function test_outsiders_unverified_and_blocked_members_cannot_chat(): void
    {
        [$item, $buyer, $id] = $this->openChat();

        $this->actingAsMember(User::factory()->withVerifiedPhone()->create());
        $this->getJson("/api/v1/conversations/{$id}/messages")->assertNotFound();
        $this->postJson("/api/v1/conversations/{$id}/messages", ['body' => 'hello'])->assertNotFound();

        $this->actingAsMember(User::factory()->create());
        $chat = $this->postJson("/api/v1/items/{$item->ulid}/conversation")->json('data.id');
        $this->postJson("/api/v1/conversations/{$chat}/messages", ['body' => 'hello'])->assertForbidden();

        $this->actingAsMember($item->user);
        $this->postJson("/api/v1/users/{$buyer->ulid}/block")->assertOk();
        $this->getJson('/api/v1/me/blocks')->assertJsonCount(1, 'data');
        $this->actingAsMember($buyer);
        $this->postJson("/api/v1/conversations/{$id}/messages", ['body' => 'hello?'])->assertForbidden()->assertJsonPath('code', 'blocked');

        $this->actingAsMember($item->user);
        $this->deleteJson("/api/v1/users/{$buyer->ulid}/block")->assertOk();
        $this->actingAsMember($buyer);
        $this->postJson("/api/v1/conversations/{$id}/messages", ['body' => 'hello again'])->assertCreated();
    }

    public function test_sellers_cannot_open_a_chat_with_themselves(): void
    {
        $item = Item::factory()->active()->create();
        $this->actingAsMember($item->user);

        $this->postJson("/api/v1/items/{$item->ulid}/conversation")->assertStatus(422);
    }

    public function test_channel_authorisation_only_lets_members_of_the_chat_in(): void
    {
        config(['broadcasting.default' => 'reverb', 'broadcasting.connections.reverb.key' => 'k', 'broadcasting.connections.reverb.secret' => 's', 'broadcasting.connections.reverb.app_id' => '1']);
        app(BroadcastManager::class)->forgetDrivers();
        // Channel rules were registered on the old driver at boot.
        require base_path('routes/channels.php');
        [, $buyer, $id] = $this->openChat();

        $this->postJson('/api/v1/broadcasting/auth', ['socket_id' => '1.1', 'channel_name' => "private-conversations.{$id}"])->assertOk();
        $this->postJson('/api/v1/broadcasting/auth', ['socket_id' => '1.1', 'channel_name' => "private-users.{$buyer->ulid}"])->assertOk();

        $this->actingAsMember(User::factory()->create());
        $this->postJson('/api/v1/broadcasting/auth', ['socket_id' => '1.1', 'channel_name' => "private-conversations.{$id}"])->assertForbidden();
    }
}
