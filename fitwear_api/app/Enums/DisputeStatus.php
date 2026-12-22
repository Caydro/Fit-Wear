<?php

namespace App\Enums;

/**
 * A disagreement on a paid deal, decided by an admin.
 */
enum DisputeStatus: string
{
    case Open = 'open';
    case ResolvedRefund = 'resolved_refund';
    case ResolvedRelease = 'resolved_release';
    case ResolvedSplit = 'resolved_split';
    case Withdrawn = 'withdrawn';
}
