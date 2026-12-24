<?php

namespace App\Filament\Resources\Items;

use App\Enums\ItemStatus;
use App\Filament\Concerns\StaffResource;
use App\Filament\Resources\Items\Pages\ListItems;
use App\Filament\Resources\Items\Pages\ViewItem;
use App\Filament\Support\Money;
use App\Models\Item;
use App\Services\Admin\AdminActions;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\ViewAction;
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
 * Listings, mainly those waiting for review.
 */
class ItemResource extends Resource
{
    use StaffResource;

    protected static ?string $model = Item::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedShoppingBag;

    protected static string|UnitEnum|null $navigationGroup = 'Content';

    protected static ?int $navigationSort = 1;

    protected static ?string $recordTitleAttribute = 'title';

    /**
     * How many listings wait for review, shown in the menu.
     */
    public static function getNavigationBadge(): ?string
    {
        $pending = Item::query()->where('status', ItemStatus::PendingReview->value)->count();

        return $pending > 0 ? (string) $pending : null;
    }

    /**
     * One listing with its photos, as a moderator needs it.
     */
    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            TextEntry::make('title')->placeholder('-'),
            TextEntry::make('user.name')->label('Owner')->placeholder('-'),
            TextEntry::make('status')->badge(),
            TextEntry::make('moderation_note')->placeholder('-'),
            TextEntry::make('deal_type')->badge()->placeholder('-'),
            TextEntry::make('price_minor')->label('Price')->formatStateUsing(fn (?int $state, Item $record): string => Money::format($state, $record->currency)),
            TextEntry::make('description')->placeholder('-')->columnSpanFull(),
            TextEntry::make('published_at')->dateTime()->placeholder('-'),
        ]);
    }

    /**
     * The listings, filtered by status.
     */
    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('title')->searchable()->limit(40)->placeholder('-'),
                TextColumn::make('user.name')->label('Owner')->searchable(),
                TextColumn::make('status')->badge(),
                TextColumn::make('moderation_note')->placeholder('-'),
                TextColumn::make('price_minor')->label('Price')->formatStateUsing(fn (?int $state, Item $record): string => Money::format($state, $record->currency)),
                TextColumn::make('created_at')->dateTime()->sortable(),
            ])
            ->filters([SelectFilter::make('status')->options(ItemStatus::class)])
            ->recordActions([
                ViewAction::make(),
                Action::make('approve')
                    ->icon(Heroicon::OutlinedCheckCircle)
                    ->color('success')
                    ->visible(fn (Item $record): bool => in_array($record->status, [ItemStatus::PendingReview, ItemStatus::Hidden], true))
                    ->requiresConfirmation()
                    ->action(fn (Item $record) => app(AdminActions::class)->setItemStatus(auth()->user(), $record, ItemStatus::Active))
                    ->successNotificationTitle('Item is live'),
                Action::make('hide')
                    ->icon(Heroicon::OutlinedEyeSlash)
                    ->color('danger')
                    ->visible(fn (Item $record): bool => in_array($record->status, [ItemStatus::Active, ItemStatus::PendingReview, ItemStatus::Paused], true))
                    ->schema([TextInput::make('note')->label('Reason shown to the owner')->required()->maxLength(300)])
                    ->action(fn (Item $record, array $data) => app(AdminActions::class)->setItemStatus(auth()->user(), $record, ItemStatus::Hidden, $data['note']))
                    ->successNotificationTitle('Item hidden'),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ListItems::route('/'),
            'view' => ViewItem::route('/{record}'),
        ];
    }
}
