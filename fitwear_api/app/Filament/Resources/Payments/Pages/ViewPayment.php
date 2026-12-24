<?php

namespace App\Filament\Resources\Payments\Pages;

use App\Filament\Resources\Payments\PaymentResource;
use Filament\Resources\Pages\ViewRecord;

/**
 * One payment.
 */
class ViewPayment extends ViewRecord
{
    protected static string $resource = PaymentResource::class;
}
