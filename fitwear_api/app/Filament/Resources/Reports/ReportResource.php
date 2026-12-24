<?php

namespace App\Filament\Resources\Reports;

use App\Enums\ReportStatus;
use App\Enums\ReportTarget;
use App\Filament\Concerns\StaffResource;
use App\Filament\Resources\Reports\Pages\ListReports;
use App\Filament\Resources\Reports\Pages\ViewReport;
use App\Models\Item;
use App\Models\Message;
use App\Models\Report;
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
 * What members reported.
 */
class ReportResource extends Resource
{
    use StaffResource;

    protected static ?string $model = Report::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedFlag;

    protected static string|UnitEnum|null $navigationGroup = 'Content';

    protected static ?int $navigationSort = 2;

    /**
     * How many reports wait, shown in the menu.
     */
    public static function getNavigationBadge(): ?string
    {
        $open = Report::query()->where('status', ReportStatus::Open->value)->count();

        return $open > 0 ? (string) $open : null;
    }

    /**
     * One report and what it is about.
     */
    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            TextEntry::make('reporter.name')->label('Reported by')->placeholder('-'),
            TextEntry::make('target_type')->badge(),
            TextEntry::make('target')->label('Reported')->state(fn (Report $record): string => self::describe($record)),
            TextEntry::make('reason')->badge(),
            TextEntry::make('details')->placeholder('-')->columnSpanFull(),
            TextEntry::make('status')->badge(),
            TextEntry::make('handler.name')->label('Handled by')->placeholder('-'),
            TextEntry::make('resolution')->placeholder('-'),
            TextEntry::make('created_at')->dateTime(),
        ]);
    }

    /**
     * The reports, with the open ones easy to find.
     */
    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('created_at')->dateTime()->sortable(),
                TextColumn::make('target_type')->badge(),
                TextColumn::make('target')->label('Reported')->state(fn (Report $record): string => self::describe($record))->limit(40),
                TextColumn::make('reason')->badge(),
                TextColumn::make('reporter.name')->label('By'),
                TextColumn::make('status')->badge(),
            ])
            ->filters([
                SelectFilter::make('status')->options(ReportStatus::class)->default(ReportStatus::Open->value),
                SelectFilter::make('target_type')->options(ReportTarget::class),
            ])
            ->recordActions([
                ViewAction::make(),
                Action::make('resolve')
                    ->icon(Heroicon::OutlinedCheck)
                    ->visible(fn (Report $record): bool => $record->status === ReportStatus::Open)
                    ->schema([
                        Select::make('outcome')->options([
                            ReportStatus::Actioned->value => 'Actioned (I hid the item or acted on the member)',
                            ReportStatus::Dismissed->value => 'Dismissed (nothing wrong)',
                        ])->required(),
                        Textarea::make('resolution')->maxLength(300),
                    ])
                    ->action(fn (Report $record, array $data) => app(AdminActions::class)->resolveReport(
                        auth()->user(),
                        $record,
                        ReportStatus::from($data['outcome']),
                        $data['resolution'] ?? null,
                    ))
                    ->successNotificationTitle('Report closed'),
            ]);
    }

    private static function describe(Report $report): string
    {
        $target = $report->target();

        return match (true) {
            $target instanceof Item => 'Item: '.($target->title ?? $target->ulid),
            $target instanceof User => 'Member: '.($target->name ?? $target->ulid),
            $target instanceof Message => 'Message: '.mb_strimwidth((string) $target->body, 0, 60, '...'),
            default => 'Removed',
        };
    }

    public static function getPages(): array
    {
        return [
            'index' => ListReports::route('/'),
            'view' => ViewReport::route('/{record}'),
        ];
    }
}
