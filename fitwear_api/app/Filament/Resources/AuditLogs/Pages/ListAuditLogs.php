<?php

namespace App\Filament\Resources\AuditLogs\Pages;

use App\Filament\Resources\AuditLogs\AuditLogResource;
use Filament\Resources\Pages\ListRecords;

/**
 * The audit log.
 */
class ListAuditLogs extends ListRecords
{
    protected static string $resource = AuditLogResource::class;
}
