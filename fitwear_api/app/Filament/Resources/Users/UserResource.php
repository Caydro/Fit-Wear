<?php

namespace App\Filament\Resources\Users;

use App\Enums\UserRole;
use App\Enums\UserStatus;
use App\Filament\Concerns\StaffResource;
use App\Filament\Resources\Users\Pages\ListUsers;
use App\Filament\Resources\Users\Pages\ViewUser;
use App\Models\User;
use App\Services\Admin\AdminActions;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

/**
 * Members and staff.
 */
class UserResource extends Resource
{
    use StaffResource;

    protected static ?string $model = User::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedUsers;

    protected static string|UnitEnum|null $navigationGroup = 'People';

    protected static ?int $navigationSort = 1;

    protected static ?string $recordTitleAttribute = 'name';

    /**
     * One member's account and activity.
     */
    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            TextEntry::make('name')->placeholder('-'),
            TextEntry::make('email')->placeholder('-'),
            TextEntry::make('phone')->placeholder('-'),
            TextEntry::make('status')->badge(),
            TextEntry::make('role')->badge(),
            TextEntry::make('phone_verified_at')->dateTime()->placeholder('-'),
            TextEntry::make('profile.rating_avg')->label('Rating')->placeholder('-'),
            TextEntry::make('profile.completed_deals_count')->label('Completed deals')->placeholder('0'),
            TextEntry::make('created_at')->dateTime(),
        ]);
    }

    /**
     * The members, searchable.
     */
    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('name')->searchable()->placeholder('-'),
                TextColumn::make('email')->searchable()->placeholder('-'),
                TextColumn::make('phone')->searchable()->placeholder('-'),
                TextColumn::make('status')->badge(),
                TextColumn::make('role')->badge(),
                TextColumn::make('created_at')->dateTime()->sortable(),
            ])
            ->filters([
                SelectFilter::make('status')->options(UserStatus::class),
                SelectFilter::make('role')->options(UserRole::class),
            ])
            ->recordActions([
                ViewAction::make(),
                Action::make('setStatus')
                    ->label('Change status')
                    ->icon(Heroicon::OutlinedShieldExclamation)
                    ->schema([
                        Select::make('status')->options(UserStatus::class)->required(),
                        Textarea::make('note')->label('Reason (kept in the audit log)')->required()->maxLength(300),
                    ])
                    ->action(fn (User $record, array $data) => app(AdminActions::class)->setUserStatus(
                        auth()->user(),
                        $record,
                        UserStatus::from($data['status']),
                        $data['note'],
                    ))
                    ->successNotificationTitle('Status updated'),
                Action::make('setRole')
                    ->label('Change role')
                    ->icon(Heroicon::OutlinedKey)
                    ->visible(fn (): bool => auth()->user()?->isAdmin() ?? false)
                    ->schema([Select::make('role')->options(UserRole::class)->required()])
                    ->requiresConfirmation()
                    ->action(fn (User $record, array $data) => app(AdminActions::class)->setUserRole(auth()->user(), $record, UserRole::from($data['role'])))
                    ->successNotificationTitle('Role updated'),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ListUsers::route('/'),
            'view' => ViewUser::route('/{record}'),
        ];
    }
}
