<?php

namespace App\Filament\Support;

/**
 * Minor units as a readable amount for admin tables.
 */
final class Money
{
    /**
     * Smallest units as a readable amount, e.g. 45050 as 450.50 EGP.
     */
    public static function format(?int $minor, ?string $currency = null): string
    {
        $currency ??= (string) config('fitwear.currency.code');

        return $minor === null ? '-' : number_format($minor / 100, 2).' '.$currency;
    }
}
