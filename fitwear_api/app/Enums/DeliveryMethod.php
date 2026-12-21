<?php

namespace App\Enums;

enum DeliveryMethod: string
{
    case Meetup = 'meetup';
    case Shipping = 'shipping';
}
