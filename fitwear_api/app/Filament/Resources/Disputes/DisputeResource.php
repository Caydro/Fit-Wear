<?php

namespace App\Filament\Resources\Disputes;

use App\Enums\DisputeStatus;
use App\Filament\Concerns\AdminOnly;
use App\Filament\Concerns\StaffResource;
use App\Filament\Resources\Disputes\Pages\ListDisputes;
use App\Filament\Resources\Disputes\Pages\ViewDispute;
use App\Filament\Support\Money;
use App\Models\Dispute;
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
 * Paid deals where the buyer reported a problem. An admin decides who gets the money.
 */
class DisputeResource extends Resource
{
    use AdminOnly;
    use StaffResource;

    protected static ?string $model = Dispute::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedScale;

    protected static string|UnitEnum|null $navigationGroup = 'Money';

    protected static ?int $navigationSort = 1;

    /**
     * How many disputes are waiting, shown in the menu.
     */
    public static function getNavigationBadge(): ?string
    {
        $open = Dispute::query()->where('status', DisputeStatus::Open->value)->count();

        return $open > 0 ? (string) $open : null;
    }

    /**
     * One dispute: the deal, both members and the money at stake.
     */
    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            TextEntry::make('deal.item.title')->label('Item')->placeholder('-'),
            TextEntry::make('opener.name')->label('Opened by'),
            TextEntry::make('reason')->badge(),
            TextEntry::make('details')->placeholder('-')->columnSpanFull(),
            TextEntry::make('status')->badge(),
            TextEntry::make('previous_deal_status')->label('Deal was'),
            TextEntry::make('refund_minor')->label('Refunded')->formatStateUsing(fn (?int $state): string => Money::format($state)),
            TextEntry::make('resolution_note')->placeholder('-'),
            TextEntry::make('created_at')->dateTime(),
        ]);
    }

    /**
     * The disputes, with the open ones easy to find.
     */
    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('created_at')->dateTime()->sortable(),
                TextColumn::make('deal.item.title')->label('Item')->limit(30),
                TextColumn::make('opener.name')->label('Opened by'),
                TextColumn::make('reason')->badge(),
                TextColumn::make('status')->badge(),
            ])
            ->filters([SelectFilter::make('status')->options(DisputeStatus::class)->default(DisputeStatus::Open->value)])
            ->recordActions([
                ViewAction::make(),
                Action::make('decide')
                    ->icon(Heroicon::OutlinedScale)
                    ->visible(fn (Dispute $record): bool => $record->status === DisputeStatus::Open)
                    ->schema([
                        Select::make('outcome')->options([
                            DisputeStatus::ResolvedRefund->value => 'Refund the payer in full',
                            DisputeStatus::ResolvedRelease->value => 'Release to the other member',
                            DisputeStatus::ResolvedSplit->value => 'Split: refund part, release the rest',
                        ])->required()->live(),
                        TextInput::make('refund_minor')->label('Refund (piastres)')->numeric()->minValue(1)
                            ->visible(fn ($get): bool => $get('outcome') === DisputeStatus::ResolvedSplit->value),
                        Textarea::make('note')->label('Decision shown to both members')->required()->maxLength(1000),
                    ])
                    ->requiresConfirmation()
                    ->action(fn (Dispute $record, array $data) => app(AdminActions::class)->resolveDispute(
                        auth()->user(),
                        $record->deal,
                        DisputeStatus::from($data['outcome']),
                        isset($data['refund_minor']) ? (int) $data['refund_minor'] : null,
                        $data['note'],
                    ))
                    ->successNotificationTitle('Dispute decided'),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ListDisputes::route('/'),
            'view' => ViewDispute::route('/{record}'),
        ];
    }
}
