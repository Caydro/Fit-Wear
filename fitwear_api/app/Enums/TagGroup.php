<?php

namespace App\Enums;

/**
 * What a tag describes, e.g. style or season.
 */
enum TagGroup: string
{
    case Season = 'season';
    case Style = 'style';
}
