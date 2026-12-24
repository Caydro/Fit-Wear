<?php

namespace App\Enums;

/**
 * How a deal starts: at the asking price, with an offer, as an exchange, or asking for a free
 * item.
 */
enum DealKind: string
{
    /** Buy at the listed price. */
    case Purchase = 'purchase';
    /** Propose a different price (negotiable items). */
    case Offer = 'offer';
    /** Offer own items, optionally with a cash top-up. */
    case Exchange = 'exchange';
    /** Ask for a free item. */
    case Request = 'request';

    /**
     * Whether the other side may answer with different terms.
     */
    public function canCounter(): bool
    {
        return in_array($this, [self::Offer, self::Exchange], true);
    }

    /**
     * What the target item becomes when the deal completes.
     */
    public function completedItemStatus(): ItemStatus
    {
        return match ($this) {
            self::Purchase, self::Offer => ItemStatus::Sold,
            self::Exchange => ItemStatus::Exchanged,
            self::Request => ItemStatus::GivenAway,
        };
    }
}
