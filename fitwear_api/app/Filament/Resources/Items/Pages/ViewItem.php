<?php

namespace App\Filament\Resources\Items\Pages;

use App\Filament\Resources\Items\ItemResource;
use Filament\Resources\Pages\ViewRecord;

/**
 * One listing, with the buttons to approve or hide it.
 */
class ViewItem extends ViewRecord
{
    protected static string $resource = ItemResource::class;
}
