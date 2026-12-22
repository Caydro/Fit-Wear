<?php

namespace App\Enums;

/**
 * Kinds of financial documents issued to members.
 */
enum InvoiceType: string
{
    case Receipt = 'receipt';
    case CommissionInvoice = 'commission_invoice';
    case PayoutStatement = 'payout_statement';
}
