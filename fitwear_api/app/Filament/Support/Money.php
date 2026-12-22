<?php

namespace App\Filament\Support;

/**
 * Minor units as a readable amount for admin tables.
 */
final class Money
{
    public static function format(?int $minor, ?string $currency = null): string
    {
        $currency ??= (string) config('fitwear.currency.code');

        return $minor === null ? '-' : number_format($minor / 100, 2).' '.$currency;
    }
}
