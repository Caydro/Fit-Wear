<?php

namespace App\Filament\Resources\Users\Pages;

use App\Filament\Resources\Users\UserResource;
use Filament\Resources\Pages\ViewRecord;

/**
 * One member, with the buttons to suspend them or change their role.
 */
class ViewUser extends ViewRecord
{
    protected static string $resource = UserResource::class;
}
