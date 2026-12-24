<?php

namespace App\Filament\Resources\Reports\Pages;

use App\Filament\Resources\Reports\ReportResource;
use Filament\Resources\Pages\ViewRecord;

/**
 * One report, with the decision buttons.
 */
class ViewReport extends ViewRecord
{
    protected static string $resource = ReportResource::class;
}
