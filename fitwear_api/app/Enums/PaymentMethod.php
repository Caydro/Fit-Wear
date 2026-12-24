<?php

namespace App\Enums;

/**
 * How a deal is paid.
 */
enum PaymentMethod: string
{
    /** Held by FitWear until the buyer confirms receipt (money milestone). */
    case InApp = 'in_app';
    /** Cash at the meet-up. Not protected. */
    case Cash = 'cash';
}
