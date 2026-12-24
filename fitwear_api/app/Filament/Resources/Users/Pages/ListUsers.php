<?php

namespace App\Filament\Resources\Users\Pages;

use App\Filament\Resources\Users\UserResource;
use Filament\Resources\Pages\ListRecords;

/**
 * The list of members.
 */
class ListUsers extends ListRecords
{
    protected static string $resource = UserResource::class;
}
