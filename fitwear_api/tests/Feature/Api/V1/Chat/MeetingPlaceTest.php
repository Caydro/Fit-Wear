<?php

namespace Tests\Feature\Api\V1\Chat;

use App\Enums\MeetingPlaceStatus;
use App\Events\MessageSent;
use App\Models\Address;
use App\Models\Conversation;
use App\Models\Item;
use App\Models\MeetingPlace;
use App\Models\User;
use App\Notifications\NewMessage;
use App\Services\Chat\ChatService;
use App\Services\Chat\ContactMasker;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Notification;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class MeetingPlaceTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    private const POINT = ['latitude' => 30.0626, 'longitude' => 31.2497, 'name' => 'City Stars, gate 4'];

    private Item $item;

    private User $buyer;

    private User $seller;

    private string $url;

    protected function setUp(): void
    {
        parent::setUp();
        Notification::fake();
        $this->item = Item::factory()->active()->create();
        $this->seller = $this->item->user;
        $this->buyer = User::factory()->withVerifiedPhone()->create();
        $this->actingAsMember($this->buyer);
        $id = $this->postJson("/api/v1/items/{$this->item->ulid}/conversation")->json('data.id');
        $this->url = "/api/v1/conversations/{$id}";
    }

    private function propose(User $member, array $place = self::POINT): string
    {
        $this->actingAsMember($member);

        return $this->postJson("{$this->url}/meeting-places", $place)->assertCreated()->json('data.message.meeting.place.id');
    }

    public function test_a_suggestion_reaches_the_other_member_live_and_by_push(): void
    {
        Event::fake([MessageSent::class]);

        $this->actingAsMember($this->buyer);
        $this->postJson("{$this->url}/meeting-places", self::POINT)
            ->assertCreated()
            ->assertJsonPath('data.message.type', 'meeting')
            ->assertJsonPath('data.message.body', null)
            ->assertJsonPath('data.message.meeting.event', 'proposed')
            ->assertJsonPath('data.message.meeting.place.name', 'City Stars, gate 4')
            ->assertJsonPath('data.message.meeting.place.proposed_by', $this->buyer->ulid)
            ->assertJsonPath('data.conversation.meeting.proposed.latitude', 30.0626)
            ->assertJsonPath('data.conversation.meeting.pinned', null);

        Event::assertDispatched(MessageSent::class, fn (MessageSent $event): bool => $event->broadcastWith()['message']['meeting']['place']['longitude'] === 31.2497);
        Notification::assertSentTo($this->seller, NewMessage::class);
    }

    public function test_accepting_pins_the_place_for_both(): void
    {
        $id = $this->propose($this->buyer);

        $this->actingAsMember($this->seller);
        $this->postJson("{$this->url}/meeting-places/{$id}/accept")
            ->assertOk()
            ->assertJsonPath('data.message.meeting.event', 'accepted')
            ->assertJsonPath('data.conversation.meeting.pinned.id', $id)
            ->assertJsonPath('data.conversation.meeting.proposed', null);

        $this->actingAsMember($this->buyer);
        $this->getJson($this->url)->assertJsonPath('data.meeting.pinned.id', $id);
        $this->getJson('/api/v1/conversations')->assertJsonPath('data.0.last_message.meeting.event', 'accepted');
        $this->getJson("{$this->url}/messages")->assertJsonCount(2, 'data')->assertJsonPath('data.1.meeting.event', 'proposed');
    }

    public function test_members_cannot_accept_their_own_suggestion(): void
    {
        $id = $this->propose($this->buyer);

        $this->postJson("{$this->url}/meeting-places/{$id}/accept")->assertStatus(422)->assertJsonPath('code', 'own_suggestion');
    }

    public function test_a_new_suggestion_replaces_the_open_one_but_the_agreed_place_stays_until_accepted(): void
    {
        $agreed = $this->propose($this->buyer);
        $this->actingAsMember($this->seller);
        $this->postJson("{$this->url}/meeting-places/{$agreed}/accept")->assertOk();

        $second = $this->propose($this->buyer, ['latitude' => 30.05, 'longitude' => 31.24, 'name' => 'Opera station']);
        $third = $this->propose($this->seller, ['latitude' => 30.04, 'longitude' => 31.23, 'name' => 'Tahrir station']);

        $this->getJson($this->url)
            ->assertJsonPath('data.meeting.pinned.id', $agreed)
            ->assertJsonPath('data.meeting.proposed.id', $third);
        $this->postJson("{$this->url}/meeting-places/{$second}/accept")->assertStatus(409)->assertJsonPath('code', 'meeting_changed');

        $this->actingAsMember($this->buyer);
        $this->postJson("{$this->url}/meeting-places/{$third}/accept")->assertJsonPath('data.conversation.meeting.pinned.id', $third);
        $this->assertSame(1, MeetingPlace::query()->where('status', MeetingPlaceStatus::Accepted)->count());
    }

    public function test_closing_says_whether_it_was_withdrawn_declined_or_removed(): void
    {
        $id = $this->propose($this->buyer);
        $this->deleteJson("{$this->url}/meeting-places/{$id}")->assertOk()->assertJsonPath('data.message.meeting.event', 'withdrawn');
        $this->deleteJson("{$this->url}/meeting-places/{$id}")->assertStatus(409);

        $id = $this->propose($this->buyer);
        $this->actingAsMember($this->seller);
        $this->deleteJson("{$this->url}/meeting-places/{$id}")->assertJsonPath('data.message.meeting.event', 'declined');

        $id = $this->propose($this->buyer);
        $this->actingAsMember($this->seller);
        $this->postJson("{$this->url}/meeting-places/{$id}/accept")->assertOk();
        $this->deleteJson("{$this->url}/meeting-places/{$id}")
            ->assertJsonPath('data.message.meeting.event', 'removed')
            ->assertJsonPath('data.conversation.meeting.pinned', null);
    }

    public function test_place_names_hide_contact_details_like_messages_do(): void
    {
        $this->actingAsMember($this->buyer);

        $this->postJson("{$this->url}/meeting-places", [...self::POINT, 'name' => 'Call 0100 123 4567'])
            ->assertJsonPath('data.message.meeting.place.name', 'Call '.ContactMasker::MASK)
            ->assertJsonPath('data.conversation.meeting.proposed.name', 'Call '.ContactMasker::MASK);
        Notification::assertSentTo($this->seller, NewMessage::class, fn (NewMessage $push): bool => ! str_contains($push->preview, '4567'));
    }

    public function test_outsiders_and_places_from_other_chats_are_not_found(): void
    {
        $id = $this->propose($this->buyer);
        $outsider = User::factory()->withVerifiedPhone()->create();
        $this->actingAsMember($outsider);

        $this->getJson("{$this->url}/meeting-places/suggestions")->assertNotFound();
        $this->postJson("{$this->url}/meeting-places", self::POINT)->assertNotFound();
        $this->postJson("{$this->url}/meeting-places/{$id}/accept")->assertNotFound();
        $this->deleteJson("{$this->url}/meeting-places/{$id}")->assertNotFound();

        $ownChat = $this->postJson("/api/v1/items/{$this->item->ulid}/conversation")->json('data.id');
        $this->postJson("/api/v1/conversations/{$ownChat}/meeting-places/{$id}/accept")->assertNotFound();
    }

    public function test_blocked_members_and_bad_coordinates_are_refused(): void
    {
        $this->actingAsMember($this->buyer);
        $this->postJson("{$this->url}/meeting-places", ['latitude' => 95, 'longitude' => 31])->assertStatus(422);

        $id = $this->propose($this->buyer);
        $this->actingAsMember($this->seller);
        $this->postJson("/api/v1/users/{$this->buyer->ulid}/block")->assertOk();
        $this->postJson("{$this->url}/meeting-places/{$id}/accept")->assertForbidden()->assertJsonPath('code', 'blocked');
    }

    public function test_the_middle_never_gives_away_the_buyers_address(): void
    {
        Address::factory()->for($this->buyer)->create(['latitude' => 30.0131, 'longitude' => 31.2089, 'is_default' => true]);

        // For the buyer: halfway between the item's public point and their address on a 0.02 degree grid.
        $this->actingAsMember($this->buyer);
        $center = $this->getJson("{$this->url}/meeting-places/suggestions")->assertOk()->json('data.center');
        $this->assertEqualsWithDelta((30.0590 + 30.02) / 2, $center['latitude'], 0.00001);
        $this->assertEqualsWithDelta((31.3330 + 31.20) / 2, $center['longitude'], 0.00001);

        // The seller asking gets nothing derived from the address: here, just the item's public point.
        $this->buyer->profile()->update(['city_id' => null]);
        $this->actingAsMember($this->seller);
        $this->getJson("{$this->url}/meeting-places/suggestions")
            ->assertJsonPath('data.center.latitude', 30.059)
            ->assertJsonPath('data.center.longitude', 31.333);
    }

    public function test_suggests_public_places_and_survives_google_failing(): void
    {
        config(['services.google_places.key' => 'server-key']);
        Http::fake(['places.googleapis.com/v1/places:searchNearby' => Http::sequence()
            ->push(['places' => [
                ['displayName' => ['text' => 'City Stars'], 'shortFormattedAddress' => 'Omar Ibn El-Khattab', 'location' => ['latitude' => 30.073, 'longitude' => 31.345]],
                ['displayName' => ['text' => 'No location']],
            ]])
            ->push('boom', 500)]);
        $this->actingAsMember($this->buyer);

        $this->getJson("{$this->url}/meeting-places/suggestions")
            ->assertJsonCount(1, 'data.places')
            ->assertJsonPath('data.places.0', ['latitude' => 30.073, 'longitude' => 31.345, 'title' => 'City Stars', 'address' => 'Omar Ibn El-Khattab']);
        $this->getJson("{$this->url}/meeting-places/suggestions")->assertOk()->assertJsonCount(0, 'data.places');
    }

    public function test_the_pin_clears_when_the_deal_completes(): void
    {
        $id = $this->propose($this->buyer);
        $this->actingAsMember($this->seller);
        $this->postJson("{$this->url}/meeting-places/{$id}/accept")->assertOk();

        $this->actingAsMember($this->buyer);
        $this->postJson("/api/v1/items/{$this->item->ulid}/deals", ['kind' => 'purchase'])->assertSuccessful();
        $deal = Conversation::query()->firstOrFail()->deals()->firstOrFail();
        app(ChatService::class)->postDealCard($deal, null, 'completed');

        $this->getJson($this->url)->assertJsonPath('data.meeting.pinned', null);
    }
}
