<?php

namespace App\Enums;

/**
 * Lifecycle of a buyer payment held in escrow.
 */
enum PaymentStatus: string
{
    case Pending = 'pending';
    case Paid = 'paid';
    case Failed = 'failed';
    case Released = 'released';
    case Refunded = 'refunded';
    case PartiallyRefunded = 'partially_refunded';
}
