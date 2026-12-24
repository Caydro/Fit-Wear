<?php

namespace App\Filament\Resources\AuditLogs;

use App\Filament\Concerns\AdminOnly;
use App\Filament\Concerns\StaffResource;
use App\Filament\Resources\AuditLogs\Pages\ListAuditLogs;
use App\Filament\Resources\AuditLogs\Pages\ViewAdminAuditLog;
use App\Models\AdminAuditLog;
use BackedEnum;
use Filament\Actions\ViewAction;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

/**
 * Everything staff did, and when. Read only.
 */
class AuditLogResource extends Resource
{
    use AdminOnly;
    use StaffResource;

    protected static ?string $model = AdminAuditLog::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedClipboardDocumentList;

    protected static string|UnitEnum|null $navigationGroup = 'System';

    protected static ?int $navigationSort = 1;

    protected static ?string $navigationLabel = 'Audit log';

    /**
     * One action with its details.
     */
    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            TextEntry::make('created_at')->dateTime(),
            TextEntry::make('admin.name')->label('By')->placeholder('System'),
            TextEntry::make('action')->badge(),
            TextEntry::make('subject_type')->placeholder('-'),
            TextEntry::make('subject_id')->placeholder('-'),
            TextEntry::make('before')->state(fn (AdminAuditLog $record): string => json_encode($record->before ?? [], JSON_UNESCAPED_UNICODE))->columnSpanFull(),
            TextEntry::make('after')->state(fn (AdminAuditLog $record): string => json_encode($record->after ?? [], JSON_UNESCAPED_UNICODE))->columnSpanFull(),
            TextEntry::make('ip')->placeholder('-'),
        ]);
    }

    /**
     * All actions, newest first.
     */
    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('created_at')->dateTime()->sortable(),
                TextColumn::make('admin.name')->label('By')->placeholder('System'),
                TextColumn::make('action')->badge()->searchable(),
                TextColumn::make('subject_type')->placeholder('-'),
                TextColumn::make('subject_id')->placeholder('-'),
            ])
            ->recordActions([ViewAction::make()]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ListAuditLogs::route('/'),
            'view' => ViewAdminAuditLog::route('/{record}'),
        ];
    }
}
