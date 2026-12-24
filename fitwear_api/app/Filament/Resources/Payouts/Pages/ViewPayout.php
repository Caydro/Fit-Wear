<?php

namespace App\Filament\Resources\Payouts\Pages;

use App\Filament\Resources\Payouts\PayoutResource;
use Filament\Resources\Pages\ViewRecord;

/**
 * One withdrawal, with the buttons to approve, pay or reject it.
 */
class ViewPayout extends ViewRecord
{
    protected static string $resource = PayoutResource::class;
}
