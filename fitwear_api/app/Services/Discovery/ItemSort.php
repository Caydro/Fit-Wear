<?php

namespace App\Services\Discovery;

enum ItemSort: string
{
    case Nearest = 'nearest';
    case Newest = 'newest';
    case PriceAsc = 'price_asc';
    case PriceDesc = 'price_desc';
    case Popular = 'popular';

    public function ascending(): bool
    {
        return in_array($this, [self::Nearest, self::PriceAsc], true);
    }
}
