<?php

namespace App\Filament\Resources\Payouts\Pages;

use App\Filament\Resources\Payouts\PayoutResource;
use Filament\Resources\Pages\ListRecords;

/**
 * The list of withdrawals.
 */
class ListPayouts extends ListRecords
{
    protected static string $resource = PayoutResource::class;
}
