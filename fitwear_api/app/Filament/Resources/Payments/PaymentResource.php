<?php

namespace App\Filament\Resources\Payments;

use App\Enums\PaymentStatus;
use App\Filament\Concerns\AdminOnly;
use App\Filament\Concerns\StaffResource;
use App\Filament\Resources\Payments\Pages\ListPayments;
use App\Filament\Resources\Payments\Pages\ViewPayment;
use App\Filament\Support\Money;
use App\Models\Payment;
use BackedEnum;
use Filament\Actions\ViewAction;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

/**
 * What buyers paid. Read only; admins only.
 */
class PaymentResource extends Resource
{
    use AdminOnly;
    use StaffResource;

    protected static ?string $model = Payment::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCreditCard;

    protected static string|UnitEnum|null $navigationGroup = 'Money';

    protected static ?int $navigationSort = 3;

    /**
     * One payment split into item, fees and VAT.
     */
    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            TextEntry::make('ulid')->label('Reference'),
            TextEntry::make('deal.item.title')->label('Item')->placeholder('-'),
            TextEntry::make('payer.name')->label('Payer'),
            TextEntry::make('payee.name')->label('Payee'),
            TextEntry::make('gateway')->badge(),
            TextEntry::make('status')->badge(),
            TextEntry::make('total_minor')->label('Total')->formatStateUsing(fn (int $state, Payment $record): string => Money::format($state, $record->currency)),
            TextEntry::make('protection_fee_minor')->label('Protection fee')->formatStateUsing(fn (int $state, Payment $record): string => Money::format($state, $record->currency)),
            TextEntry::make('refunded_minor')->label('Refunded')->formatStateUsing(fn (int $state, Payment $record): string => Money::format($state, $record->currency)),
            TextEntry::make('gateway_transaction_id')->label('Gateway transaction')->placeholder('-'),
            TextEntry::make('paid_at')->dateTime()->placeholder('-'),
        ]);
    }

    /**
     * The payments, newest first.
     */
    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('created_at')->dateTime()->sortable(),
                TextColumn::make('payer.name')->label('Payer')->searchable(),
                TextColumn::make('total_minor')->label('Total')->formatStateUsing(fn (int $state, Payment $record): string => Money::format($state, $record->currency)),
                TextColumn::make('gateway')->badge(),
                TextColumn::make('status')->badge(),
            ])
            ->filters([SelectFilter::make('status')->options(PaymentStatus::class)])
            ->recordActions([ViewAction::make()]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ListPayments::route('/'),
            'view' => ViewPayment::route('/{record}'),
        ];
    }
}
