<?php

namespace App\Enums;

/**
 * Who pays for shipping.
 */
enum ShippingPayer: string
{
    case Seller = 'seller';
    case Buyer = 'buyer';
}
