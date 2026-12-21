<?php

namespace Tests\Feature\Api\V1;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class PlacesTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    public function test_places_require_sign_in(): void
    {
        $this->getJson('/api/v1/places/autocomplete?q=cai')->assertUnauthorized();
    }

    public function test_without_a_key_search_falls_back_to_known_cities(): void
    {
        config(['services.google_places.key' => null]);
        Http::fake();
        $this->actingAsMember();

        $suggestion = $this->getJson('/api/v1/places/autocomplete?q=Ale')
            ->assertOk()
            ->assertJsonPath('data.0.place_id', 'city:alexandria')
            ->json('data.0.place_id');

        $this->getJson("/api/v1/places/{$suggestion}")
            ->assertOk()
            ->assertJsonPath('data.city.slug', 'alexandria');

        $this->getJson('/api/v1/places/reverse-geocode?lat=30.05&lng=31.24')
            ->assertOk()
            ->assertJsonPath('data.city.slug', 'cairo')
            ->assertJsonPath('data.area', null);
        Http::assertNothingSent();
    }

    public function test_with_a_key_google_results_are_mapped(): void
    {
        config(['services.google_places.key' => 'server-key']);
        Http::fake([
            'places.googleapis.com/v1/places:autocomplete' => Http::response(['suggestions' => [[
                'placePrediction' => [
                    'placeId' => 'abc',
                    'text' => ['text' => 'City Stars, Nasr City'],
                    'structuredFormat' => ['mainText' => ['text' => 'City Stars'], 'secondaryText' => ['text' => 'Nasr City, Cairo']],
                ],
            ]]]),
            'maps.googleapis.com/*' => Http::response(['results' => [[
                'formatted_address' => 'Omar Ibn El Khattab, Nasr City',
                'address_components' => [['long_name' => 'Nasr City', 'types' => ['sublocality', 'political']]],
            ]]]),
        ]);
        $this->actingAsMember();

        $this->getJson('/api/v1/places/autocomplete?q=city%20stars&lat=30.07&lng=31.34')
            ->assertOk()
            ->assertJsonPath('data.0', ['place_id' => 'abc', 'title' => 'City Stars', 'subtitle' => 'Nasr City, Cairo']);
        $this->getJson('/api/v1/places/reverse-geocode?lat=30.07&lng=31.34')
            ->assertJsonPath('data.area', 'Nasr City')
            ->assertJsonPath('data.city.slug', 'cairo');

        Http::assertSent(fn ($request) => $request->hasHeader('X-Goog-Api-Key', 'server-key') || str_contains($request->url(), 'key=server-key'));
    }

    public function test_google_failures_fall_back_instead_of_erroring(): void
    {
        config(['services.google_places.key' => 'server-key']);
        Http::fake(['*' => Http::response('boom', 500)]);
        $this->actingAsMember();

        $this->getJson('/api/v1/places/autocomplete?q=Cai')->assertOk()->assertJsonPath('data.0.place_id', 'city:cairo');
        $this->getJson('/api/v1/places/reverse-geocode?lat=30.05&lng=31.24')->assertOk()->assertJsonPath('data.city.slug', 'cairo');
    }
}
