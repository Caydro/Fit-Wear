<?php

namespace App\Filament\Resources\Items\Pages;

use App\Filament\Resources\Items\ItemResource;
use Filament\Resources\Pages\ListRecords;

/**
 * The list of listings.
 */
class ListItems extends ListRecords
{
    protected static string $resource = ItemResource::class;
}
