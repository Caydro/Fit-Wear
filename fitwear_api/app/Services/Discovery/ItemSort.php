<?php

namespace App\Services\Discovery;

/**
 * The order of search results.
 */
enum ItemSort: string
{
    case Nearest = 'nearest';
    case Newest = 'newest';
    case PriceAsc = 'price_asc';
    case PriceDesc = 'price_desc';
    case Popular = 'popular';

    /**
     * Whether small values come first, as with price and distance.
     */
    public function ascending(): bool
    {
        return in_array($this, [self::Nearest, self::PriceAsc], true);
    }
}
