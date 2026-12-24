<?php

namespace App\Services\Geo;

use App\Models\City;

/**
 * Finds the closest seeded city to a point. Used to tag addresses and items with a city
 * (for the "same city" filter) without depending on an external geocoder.
 */
class NearestCityResolver
{
    private const EARTH_RADIUS_KM = 6371.0;

    /** Points further than this from every known city get no city. */
    private const MAX_DISTANCE_KM = 60.0;

    /**
     * The closest known city, or null when all are too far away.
     */
    public function resolve(float $latitude, float $longitude): ?City
    {
        $best = null;
        $bestDistance = INF;

        foreach (City::query()->active()->get(['id', 'slug', 'name_en', 'name_ar', 'governorate_en', 'governorate_ar', 'latitude', 'longitude']) as $city) {
            $distance = self::distanceKm($latitude, $longitude, $city->latitude, $city->longitude);

            if ($distance < $bestDistance) {
                $best = $city;
                $bestDistance = $distance;
            }
        }

        return $bestDistance <= self::MAX_DISTANCE_KM ? $best : null;
    }

    /**
     * Great-circle distance (haversine).
     */
    public static function distanceKm(float $lat1, float $lng1, float $lat2, float $lng2): float
    {
        $dLat = deg2rad($lat2 - $lat1);
        $dLng = deg2rad($lng2 - $lng1);
        $a = sin($dLat / 2) ** 2 + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($dLng / 2) ** 2;

        return self::EARTH_RADIUS_KM * 2 * atan2(sqrt($a), sqrt(1 - $a));
    }
}
