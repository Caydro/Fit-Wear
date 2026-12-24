<?php

namespace App\Enums;

/**
 * Who a piece of clothing is for.
 */
enum Audience: string
{
    case Men = 'men';
    case Women = 'women';
    case Unisex = 'unisex';
    case Boys = 'boys';
    case Girls = 'girls';
    case Baby = 'baby';

    /**
     * @return list<string>
     */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }

    /**
     * @return list<string>
     */
    public static function adults(): array
    {
        return [self::Men->value, self::Women->value, self::Unisex->value];
    }

    /**
     * @return list<string>
     */
    public static function kids(): array
    {
        return [self::Boys->value, self::Girls->value, self::Baby->value];
    }
}
