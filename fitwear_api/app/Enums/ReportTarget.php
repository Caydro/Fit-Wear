<?php

namespace App\Enums;

/**
 * What was reported.
 */
enum ReportTarget: string
{
    case Item = 'item';
    case User = 'user';
    case Message = 'message';
}
