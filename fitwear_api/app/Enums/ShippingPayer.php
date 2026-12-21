<?php

namespace App\Enums;

enum ShippingPayer: string
{
    case Seller = 'seller';
    case Buyer = 'buyer';
}
