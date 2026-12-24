<?php

namespace App\Enums;

/**
 * How far the copy of a member's data is.
 */
enum DataExportStatus: string
{
    case Pending = 'pending';
    case Ready = 'ready';
    case Failed = 'failed';
}
