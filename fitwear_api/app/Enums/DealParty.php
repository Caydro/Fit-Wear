<?php

namespace App\Enums;

/**
 * One of the two sides of a deal.
 */
enum DealParty: string
{
    case Buyer = 'buyer';
    case Seller = 'seller';
}
