<?php

namespace App\Enums;

/**
 * How an item changes hands.
 */
enum DeliveryMethod: string
{
    case Meetup = 'meetup';
    case Shipping = 'shipping';
}
