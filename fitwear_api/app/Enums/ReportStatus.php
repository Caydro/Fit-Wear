<?php

namespace App\Enums;

/**
 * Whether a moderator has looked at a report, and what they decided.
 */
enum ReportStatus: string
{
    case Open = 'open';
    /** Something was done: item hidden, member warned or suspended. */
    case Actioned = 'actioned';
    case Dismissed = 'dismissed';
}
