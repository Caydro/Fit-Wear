<?php

namespace App\Enums;

/**
 * Normal balance side: assets grow with debits, the others with credits.
 */
enum LedgerAccountType: string
{
    case Asset = 'asset';
    case Liability = 'liability';
    case Revenue = 'revenue';
}
