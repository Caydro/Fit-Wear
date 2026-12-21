<?php

namespace App\Enums;

enum DealType: string
{
    case Exchange = 'exchange';
    case Sell = 'sell';
    case ExchangeOrSell = 'exchange_or_sell';
    case GiveAway = 'give_away';

    public function needsPrice(): bool
    {
        return in_array($this, [self::Sell, self::ExchangeOrSell], true);
    }

    public function acceptsExchange(): bool
    {
        return in_array($this, [self::Exchange, self::ExchangeOrSell], true);
    }
}
