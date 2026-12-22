<?php

namespace App\Support\Places;

use App\Http\Resources\CityResource;
use App\Models\City;
use App\Services\Geo\NearestCityResolver;
use App\Support\Http\CacheCircuitBreaker;
use Illuminate\Http\Client\PendingRequest;
use Illuminate\Support\Facades\Http;
use RuntimeException;

/**
 * Address search and reverse geocoding through the server, so the Google key never ships in
 * the app. Without a key, or while Google is failing, it falls back to the seeded city list.
 */
class PlacesService
{
    private const AUTOCOMPLETE_URL = 'https://places.googleapis.com/v1/places:autocomplete';

    private const DETAILS_URL = 'https://places.googleapis.com/v1/places/';

    private const NEARBY_URL = 'https://places.googleapis.com/v1/places:searchNearby';

    /** Busy public places, which are the safest to meet a stranger at. */
    private const MEETING_TYPES = ['shopping_mall', 'cafe', 'subway_station', 'train_station', 'library'];

    private const GEOCODE_URL = 'https://maps.googleapis.com/maps/api/geocode/json';

    private const CITY_PREFIX = 'city:';

    private const BIAS_RADIUS_METERS = 30000.0;

    private CacheCircuitBreaker $breaker;

    public function __construct(private NearestCityResolver $cities)
    {
        $this->breaker = new CacheCircuitBreaker('google-places');
    }

    /**
     * @return list<array{place_id: string, title: string, subtitle: ?string}>
     */
    public function autocomplete(string $query, ?float $lat, ?float $lng): array
    {
        $fallback = fn (): array => $this->citySuggestions($query);

        if (! $this->hasKey()) {
            return $fallback();
        }

        return $this->breaker->call(function () use ($query, $lat, $lng): array {
            $body = [
                'input' => $query,
                'languageCode' => app()->getLocale(),
                'includedRegionCodes' => ['eg'],
            ];

            if ($lat !== null && $lng !== null) {
                $body['locationBias'] = ['circle' => [
                    'center' => ['latitude' => $lat, 'longitude' => $lng],
                    'radius' => self::BIAS_RADIUS_METERS,
                ]];
            }

            $json = $this->google()->post(self::AUTOCOMPLETE_URL, $body)->throw()->json();

            return collect($json['suggestions'] ?? [])
                ->pluck('placePrediction')
                ->filter()
                ->map(fn (array $prediction): array => [
                    'place_id' => (string) $prediction['placeId'],
                    'title' => (string) ($prediction['structuredFormat']['mainText']['text'] ?? $prediction['text']['text'] ?? ''),
                    'subtitle' => $prediction['structuredFormat']['secondaryText']['text'] ?? null,
                ])
                ->values()
                ->all();
        }, $fallback);
    }

    /**
     * @return array{place_id: string, latitude: float, longitude: float, title: string, address: ?string, city: ?array<string, mixed>}|null
     */
    public function details(string $placeId): ?array
    {
        if (str_starts_with($placeId, self::CITY_PREFIX)) {
            $city = City::query()->active()->where('slug', substr($placeId, strlen(self::CITY_PREFIX)))->first();

            return $city === null ? null : [
                'place_id' => $placeId,
                'latitude' => $city->latitude,
                'longitude' => $city->longitude,
                'title' => $city->localizedName(),
                'address' => $city->localizedGovernorate(),
                'city' => $this->presentCity($city),
            ];
        }

        if (! $this->hasKey()) {
            return null;
        }

        return $this->breaker->call(function () use ($placeId): array {
            $json = $this->google()
                ->withHeaders(['X-Goog-FieldMask' => 'id,displayName,formattedAddress,location'])
                ->get(self::DETAILS_URL.rawurlencode($placeId), ['languageCode' => app()->getLocale()])
                ->throw()
                ->json();

            $lat = (float) ($json['location']['latitude'] ?? throw new RuntimeException('Place without location'));
            $lng = (float) $json['location']['longitude'];

            return [
                'place_id' => $placeId,
                'latitude' => $lat,
                'longitude' => $lng,
                'title' => (string) ($json['displayName']['text'] ?? ''),
                'address' => $json['formattedAddress'] ?? null,
                'city' => $this->presentCity($this->cities->resolve($lat, $lng)),
            ];
        }, fn (): ?array => null);
    }

    /**
     * Popular public places around a point; empty without a key or while Google is failing.
     *
     * @return list<array{latitude: float, longitude: float, title: string, address: ?string}>
     */
    public function publicPlacesNear(float $lat, float $lng): array
    {
        if (! $this->hasKey()) {
            return [];
        }

        return $this->breaker->call(function () use ($lat, $lng): array {
            $json = $this->google()
                ->withHeaders(['X-Goog-FieldMask' => 'places.displayName,places.shortFormattedAddress,places.location'])
                ->post(self::NEARBY_URL, [
                    'includedTypes' => self::MEETING_TYPES,
                    'maxResultCount' => (int) config('fitwear.meetings.suggested_places'),
                    'languageCode' => app()->getLocale(),
                    'locationRestriction' => ['circle' => [
                        'center' => ['latitude' => $lat, 'longitude' => $lng],
                        'radius' => (float) config('fitwear.meetings.search_radius_meters'),
                    ]],
                ])
                ->throw()
                ->json();

            return collect($json['places'] ?? [])
                ->filter(fn (array $place): bool => isset($place['location']['latitude'], $place['location']['longitude'], $place['displayName']['text']))
                ->map(fn (array $place): array => [
                    'latitude' => (float) $place['location']['latitude'],
                    'longitude' => (float) $place['location']['longitude'],
                    'title' => (string) $place['displayName']['text'],
                    'address' => $place['shortFormattedAddress'] ?? null,
                ])
                ->values()
                ->all();
        }, fn (): array => []);
    }

    /**
     * Area and city for a map point (the pin in the location picker).
     *
     * @return array{area: ?string, address: ?string, city: ?array<string, mixed>}
     */
    public function reverseGeocode(float $lat, float $lng): array
    {
        $city = $this->presentCity($this->cities->resolve($lat, $lng));
        $fallback = fn (): array => ['area' => null, 'address' => null, 'city' => $city];

        if (! $this->hasKey()) {
            return $fallback();
        }

        return $this->breaker->call(function () use ($lat, $lng, $city): array {
            $json = Http::connectTimeout(5)->timeout(8)
                ->get(self::GEOCODE_URL, [
                    'latlng' => $lat.','.$lng,
                    'language' => app()->getLocale(),
                    'key' => config('services.google_places.key'),
                ])
                ->throw()
                ->json();

            $first = $json['results'][0] ?? null;
            $area = collect($first['address_components'] ?? [])
                ->first(fn (array $component): bool => array_intersect($component['types'] ?? [], ['sublocality', 'sublocality_level_1', 'neighborhood']) !== []);

            return [
                'area' => $area['long_name'] ?? null,
                'address' => $first['formatted_address'] ?? null,
                'city' => $city,
            ];
        }, $fallback);
    }

    /**
     * @return list<array{place_id: string, title: string, subtitle: ?string}>
     */
    private function citySuggestions(string $query): array
    {
        $escaped = addcslashes($query, '%_\\');

        return City::query()
            ->active()
            ->where(fn ($inner) => $inner->where('name_en', 'like', $escaped.'%')->orWhere('name_ar', 'like', $escaped.'%'))
            ->orderBy('sort')
            ->limit(8)
            ->get()
            ->map(fn (City $city): array => [
                'place_id' => self::CITY_PREFIX.$city->slug,
                'title' => $city->localizedName(),
                'subtitle' => $city->localizedGovernorate(),
            ])
            ->all();
    }

    /**
     * @return array<string, mixed>|null
     */
    private function presentCity(?City $city): ?array
    {
        return $city === null ? null : CityResource::make($city)->resolve();
    }

    private function hasKey(): bool
    {
        return filled(config('services.google_places.key'));
    }

    private function google(): PendingRequest
    {
        return Http::connectTimeout(5)->timeout(8)->withHeaders([
            'X-Goog-Api-Key' => (string) config('services.google_places.key'),
        ]);
    }
}
