<?php

namespace App\Enums;

/**
 * Where a listing stands. Only active ones can be found and dealt for.
 */
enum ItemStatus: string
{
    case Draft = 'draft';
    case PendingReview = 'pending_review';
    case Active = 'active';
    case Paused = 'paused';
    case Reserved = 'reserved';
    case Sold = 'sold';
    case Exchanged = 'exchanged';
    case GivenAway = 'given_away';
    case Hidden = 'hidden';

    /**
     * Statuses other members can open.
     *
     * @return list<self>
     */
    public static function publiclyVisible(): array
    {
        return [self::Active, self::Reserved, self::Sold, self::Exchanged, self::GivenAway];
    }

    /**
     * The owner can still change the listing's details.
     */
    public function isEditable(): bool
    {
        return in_array($this, [self::Draft, self::PendingReview, self::Active, self::Paused], true);
    }

    /**
     * Finished deals and moderator holds can't be deleted by the owner.
     */
    public function isDeletable(): bool
    {
        return in_array($this, [self::Draft, self::PendingReview, self::Active, self::Paused], true);
    }
}
