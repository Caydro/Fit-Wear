<?php

namespace App\Enums;

/**
 * Keys of versioned fee settings. Rates are basis points (1% = 100), amounts are minor units (piastres).
 */
enum FeeKey: string
{
    case CommissionRateBps = 'commission_rate_bps';
    case CommissionMinimumMinor = 'commission_minimum_minor';
    case ProtectionRateBps = 'protection_rate_bps';
    case ProtectionFixedMinor = 'protection_fixed_minor';
    case VatRateBps = 'vat_rate_bps';
    case PayoutMinimumMinor = 'payout_minimum_minor';
    case PayoutFeeMinor = 'payout_fee_minor';
}
