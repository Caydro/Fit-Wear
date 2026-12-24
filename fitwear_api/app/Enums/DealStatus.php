<?php

namespace App\Enums;

/**
 * Server-side state machine; the app only asks for transitions.
 * pending -> countered <-> countered -> accepted -> scheduled -> (shipped) -> completed,
 * or declined / expired / cancelled. Payment and disputes join with the money milestone.
 */
enum DealStatus: string
{
    case Pending = 'pending';
    case Countered = 'countered';
    case Accepted = 'accepted';
    /** Paying in the app: waiting for the gateway to confirm. */
    case AwaitingPayment = 'awaiting_payment';
    case Scheduled = 'scheduled';
    case Shipped = 'shipped';
    /** Paid deal on hold until an admin decides. */
    case Disputed = 'disputed';
    case Completed = 'completed';
    case Declined = 'declined';
    case Expired = 'expired';
    case Cancelled = 'cancelled';

    /**
     * Waiting for the other side's answer.
     *
     * @return list<self>
     */
    public static function negotiating(): array
    {
        return [self::Pending, self::Countered];
    }

    /**
     * Agreed and items reserved, not yet finished.
     *
     * @return list<self>
     */
    public static function inProgress(): array
    {
        return [self::Accepted, self::AwaitingPayment, self::Scheduled, self::Shipped, self::Disputed];
    }

    /**
     * @return list<self>
     */
    public static function open(): array
    {
        return [...self::negotiating(), ...self::inProgress()];
    }

    /**
     * Still going: being negotiated or carried out.
     */
    public function isOpen(): bool
    {
        return in_array($this, self::open(), true);
    }

    /**
     * @return list<string>
     */
    public static function values(array $statuses): array
    {
        return array_map(fn (self $status): string => $status->value, $statuses);
    }
}
