<?php

namespace App\Enums;

/**
 * What the owner wants for an item: money, an exchange, either, or nothing.
 */
enum DealType: string
{
    case Exchange = 'exchange';
    case Sell = 'sell';
    case ExchangeOrSell = 'exchange_or_sell';
    case GiveAway = 'give_away';

    /**
     * Whether the listing must have a price.
     */
    public function needsPrice(): bool
    {
        return in_array($this, [self::Sell, self::ExchangeOrSell], true);
    }

    /**
     * Whether other items can be offered for it.
     */
    public function acceptsExchange(): bool
    {
        return in_array($this, [self::Exchange, self::ExchangeOrSell], true);
    }
}
