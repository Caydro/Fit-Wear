<?php

namespace App\Enums;

enum ReportStatus: string
{
    case Open = 'open';
    /** Something was done: item hidden, member warned or suspended. */
    case Actioned = 'actioned';
    case Dismissed = 'dismissed';
}
