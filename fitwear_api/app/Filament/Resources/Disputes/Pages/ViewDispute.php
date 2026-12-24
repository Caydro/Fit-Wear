<?php

namespace App\Filament\Resources\Disputes\Pages;

use App\Filament\Resources\Disputes\DisputeResource;
use Filament\Resources\Pages\ViewRecord;

/**
 * One dispute, with the decision buttons.
 */
class ViewDispute extends ViewRecord
{
    protected static string $resource = DisputeResource::class;
}
