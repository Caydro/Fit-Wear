<?php

namespace App\Filament\Resources\Payouts;

use App\Enums\PayoutStatus;
use App\Filament\Concerns\AdminOnly;
use App\Filament\Concerns\StaffResource;
use App\Filament\Resources\Payouts\Pages\ListPayouts;
use App\Filament\Resources\Payouts\Pages\ViewPayout;
use App\Filament\Support\Money;
use App\Models\Payout;
use App\Services\Admin\AdminActions;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

/**
 * Money members asked to withdraw. Admins only.
 */
class PayoutResource extends Resource
{
    use AdminOnly;
    use StaffResource;

    protected static ?string $model = Payout::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBanknotes;

    protected static string|UnitEnum|null $navigationGroup = 'Money';

    protected static ?int $navigationSort = 2;

    /**
     * How many withdrawals wait, shown in the menu.
     */
    public static function getNavigationBadge(): ?string
    {
        $waiting = Payout::query()->whereIn('status', [PayoutStatus::Requested->value, PayoutStatus::Approved->value])->count();

        return $waiting > 0 ? (string) $waiting : null;
    }

    /**
     * One withdrawal and where the money should go.
     */
    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            TextEntry::make('user.name')->label('Member'),
            TextEntry::make('status')->badge(),
            TextEntry::make('method')->badge(),
            TextEntry::make('amount_minor')->label('Amount')->formatStateUsing(fn (int $state, Payout $record): string => Money::format($state, $record->currency)),
            TextEntry::make('fee_minor')->label('Fee')->formatStateUsing(fn (int $state, Payout $record): string => Money::format($state, $record->currency)),
            TextEntry::make('net')->label('Send')->state(fn (Payout $record): string => Money::format($record->netMinor(), $record->currency)),
            TextEntry::make('destination')->label('Send to')->state(fn (Payout $record): string => collect($record->destination)->map(fn ($v, $k) => "{$k}: {$v}")->implode(' | ')),
            TextEntry::make('reference')->placeholder('-'),
            TextEntry::make('note')->placeholder('-'),
            TextEntry::make('created_at')->dateTime(),
        ]);
    }

    /**
     * The withdrawals, with the waiting ones easy to find.
     */
    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('created_at')->dateTime()->sortable(),
                TextColumn::make('user.name')->label('Member')->searchable(),
                TextColumn::make('method')->badge(),
                TextColumn::make('amount_minor')->label('Amount')->formatStateUsing(fn (int $state, Payout $record): string => Money::format($state, $record->currency)),
                TextColumn::make('status')->badge(),
            ])
            ->filters([SelectFilter::make('status')->options(PayoutStatus::class)])
            ->recordActions([
                ViewAction::make(),
                Action::make('approve')
                    ->icon(Heroicon::OutlinedCheck)
                    ->visible(fn (Payout $record): bool => $record->status === PayoutStatus::Requested)
                    ->requiresConfirmation()
                    ->action(fn (Payout $record) => app(AdminActions::class)->approvePayout(auth()->user(), $record))
                    ->successNotificationTitle('Payout approved'),
                Action::make('markPaid')
                    ->label('Mark sent')
                    ->icon(Heroicon::OutlinedPaperAirplane)
                    ->color('success')
                    ->visible(fn (Payout $record): bool => $record->status === PayoutStatus::Approved)
                    ->schema([TextInput::make('reference')->label('Bank or wallet reference')->required()->maxLength(120)])
                    ->action(fn (Payout $record, array $data) => app(AdminActions::class)->markPayoutPaid(auth()->user(), $record, $data['reference']))
                    ->successNotificationTitle('Payout marked sent'),
                Action::make('reject')
                    ->icon(Heroicon::OutlinedXMark)
                    ->color('danger')
                    ->visible(fn (Payout $record): bool => $record->status->isOpen())
                    ->schema([
                        Select::make('outcome')->options([PayoutStatus::Rejected->value => 'Rejected', PayoutStatus::Failed->value => 'Failed at the bank'])->required(),
                        Textarea::make('note')->label('Reason shown to the member')->required()->maxLength(300),
                    ])
                    ->action(fn (Payout $record, array $data) => app(AdminActions::class)->reversePayout(auth()->user(), $record, PayoutStatus::from($data['outcome']), $data['note']))
                    ->successNotificationTitle('Money returned to the wallet'),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ListPayouts::route('/'),
            'view' => ViewPayout::route('/{record}'),
        ];
    }
}
