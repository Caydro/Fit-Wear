<?php

namespace App\Services\Geo;

/**
 * Moves a point a random distance (within a ring) in a random direction, so other members
 * see roughly where an item is without learning the seller's home. Computed once per location
 * and stored: recomputing on every request would let someone average the noise away.
 */
class PublicLocation
{
    public const MIN_OFFSET_METERS = 300;

    public const MAX_OFFSET_METERS = 500;

    private const METERS_PER_DEGREE_LAT = 111_320.0;

    /**
     * @return array{0: float, 1: float} [latitude, longitude]
     */
    public function offset(float $latitude, float $longitude): array
    {
        $distance = random_int(self::MIN_OFFSET_METERS, self::MAX_OFFSET_METERS);
        $bearing = deg2rad(random_int(0, 359_999) / 1000);

        $dLat = ($distance * cos($bearing)) / self::METERS_PER_DEGREE_LAT;
        $dLng = ($distance * sin($bearing)) / (self::METERS_PER_DEGREE_LAT * max(cos(deg2rad($latitude)), 0.01));

        return [round($latitude + $dLat, 7), round($longitude + $dLng, 7)];
    }
}
