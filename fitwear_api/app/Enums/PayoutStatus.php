<?php

namespace App\Enums;

/**
 * A withdrawal from the wallet.
 */
enum PayoutStatus: string
{
    case Requested = 'requested';
    case Approved = 'approved';
    case Paid = 'paid';
    case Rejected = 'rejected';
    case Failed = 'failed';

    /**
     * Money has left the wallet but hasn't arrived yet.
     */
    public function isOpen(): bool
    {
        return in_array($this, [self::Requested, self::Approved], true);
    }
}
