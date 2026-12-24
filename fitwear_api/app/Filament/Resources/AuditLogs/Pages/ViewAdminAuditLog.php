<?php

namespace App\Filament\Resources\AuditLogs\Pages;

use App\Filament\Resources\AuditLogs\AuditLogResource;
use Filament\Resources\Pages\ViewRecord;

/**
 * One entry of the audit log.
 */
class ViewAdminAuditLog extends ViewRecord
{
    protected static string $resource = AuditLogResource::class;
}
