<?php

namespace App\Enums;

/**
 * Where a payout goes.
 */
enum PayoutMethod: string
{
    case BankAccount = 'bank_account';
    case MobileWallet = 'mobile_wallet';
}
