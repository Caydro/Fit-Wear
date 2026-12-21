<?php

namespace Tests\Feature\Api\V1\Me;

use App\Http\Requests\Me\AddressRequest;
use App\Models\Address;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class AddressTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    private const NASR_CITY = ['latitude' => 30.0566, 'longitude' => 31.3301];

    public function test_the_first_place_becomes_default_and_gets_its_city(): void
    {
        $this->actingAsMember();

        $this->postJson('/api/v1/me/addresses', ['label' => 'Home', ...self::NASR_CITY, 'area' => 'Nasr City'])
            ->assertCreated()
            ->assertJsonPath('data.is_default', true)
            ->assertJsonPath('data.city.slug', 'cairo');
    }

    public function test_making_a_place_default_clears_the_previous_default(): void
    {
        $user = $this->actingAsMember();
        $home = Address::factory()->for($user)->create(['is_default' => true]);

        $work = $this->postJson('/api/v1/me/addresses', ['label' => 'Work', ...self::NASR_CITY, 'is_default' => true])
            ->assertCreated()
            ->json('data.id');

        $this->assertFalse($home->refresh()->is_default);
        $this->getJson('/api/v1/me/addresses')->assertJsonPath('data.0.id', $work);
    }

    public function test_a_place_far_from_any_known_city_has_no_city(): void
    {
        $this->actingAsMember();

        $this->postJson('/api/v1/me/addresses', ['label' => 'Desert', 'latitude' => 23.0, 'longitude' => 28.0])
            ->assertCreated()
            ->assertJsonPath('data.city', null);
    }

    public function test_updating_and_deleting_reassigns_the_default(): void
    {
        $user = $this->actingAsMember();
        $home = Address::factory()->for($user)->create(['is_default' => true]);
        $work = Address::factory()->for($user)->create();

        $this->putJson("/api/v1/me/addresses/{$work->ulid}", ['label' => 'Office'])->assertOk()->assertJsonPath('data.label', 'Office');
        $this->deleteJson("/api/v1/me/addresses/{$home->ulid}")->assertOk();

        $this->assertTrue($work->refresh()->is_default);
    }

    public function test_members_cannot_touch_other_members_places(): void
    {
        $this->actingAsMember();
        $someoneElses = Address::factory()->for(User::factory())->create();

        $this->putJson("/api/v1/me/addresses/{$someoneElses->ulid}", ['label' => 'Mine'])->assertForbidden();
        $this->deleteJson("/api/v1/me/addresses/{$someoneElses->ulid}")->assertForbidden();
        $this->getJson('/api/v1/me/addresses')->assertJsonCount(0, 'data');
    }

    public function test_there_is_a_limit_on_saved_places(): void
    {
        $user = $this->actingAsMember();
        Address::factory()->for($user)->count(AddressRequest::MAX_ADDRESSES)->create();

        $this->postJson('/api/v1/me/addresses', ['label' => 'One more', ...self::NASR_CITY])
            ->assertStatus(422)
            ->assertJsonValidationErrors('label');
    }

    public function test_coordinates_are_validated(): void
    {
        $this->actingAsMember();

        $this->postJson('/api/v1/me/addresses', ['label' => '', 'latitude' => 91, 'longitude' => 'x'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['label', 'latitude', 'longitude']);
    }
}
