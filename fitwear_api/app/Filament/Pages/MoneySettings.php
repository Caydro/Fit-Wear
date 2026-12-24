<?php

namespace App\Filament\Pages;

use App\Enums\FeeKey;
use App\Filament\Concerns\AdminOnly;
use App\Models\ReconciliationRun;
use App\Services\Admin\AdminActions;
use App\Services\Admin\FinancialReport;
use App\Services\Admin\ReconciliationService;
use App\Services\Settings\AppSettings;
use App\Services\Settings\FeeSettings;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Pages\Page;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Carbon;
use Symfony\Component\HttpFoundation\StreamedResponse;
use UnitEnum;

/**
 * Fees, the payments switch, financial reports and reconciliation, in one place for admins.
 * Every change goes through AdminActions and lands in the audit log.
 */
class MoneySettings extends Page
{
    protected string $view = 'filament.pages.money-settings';

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCog6Tooth;

    protected static string|UnitEnum|null $navigationGroup = 'Money';

    protected static ?string $navigationLabel = 'Fees and reports';

    protected static ?int $navigationSort = 9;

    /**
     * Money is for admins only.
     */
    public static function canAccess(): bool
    {
        return self::canViewAny();
    }

    use AdminOnly;

    /**
     * @return array<string, int>
     */
    public function getFees(): array
    {
        return app(FeeSettings::class)->current();
    }

    /**
     * Whether members can pay in the app right now.
     */
    public function getPaymentsEnabled(): bool
    {
        return (bool) app(AppSettings::class)->get('payments_enabled', false);
    }

    /**
     * The latest check of the books.
     */
    public function getLastRun(): ?ReconciliationRun
    {
        return ReconciliationRun::query()->latest('id')->first();
    }

    /**
     * Changing fees, switching payments on or off, exporting a report and checking the books now.
     */
    protected function getHeaderActions(): array
    {
        return [
            Action::make('changeFee')
                ->label('Change a fee')
                ->icon(Heroicon::OutlinedAdjustmentsHorizontal)
                ->schema([
                    Select::make('key')->options(collect(FeeKey::cases())->mapWithKeys(fn (FeeKey $key) => [$key->value => $key->value]))->required(),
                    TextInput::make('value')->label('New value (basis points or piastres)')->numeric()->minValue(0)->required(),
                ])
                ->requiresConfirmation()
                ->modalDescription('Applies from now. Deals already agreed keep the fees they were made with.')
                ->action(fn (array $data) => app(AdminActions::class)->setFee(auth()->user(), FeeKey::from($data['key']), (int) $data['value']))
                ->successNotificationTitle('Fee updated'),
            Action::make('payments')
                ->label('In-app payments')
                ->icon(Heroicon::OutlinedCreditCard)
                ->schema([Toggle::make('enabled')->label('Members can pay in the app')->default(fn (): bool => $this->getPaymentsEnabled())])
                ->action(fn (array $data) => app(AdminActions::class)->setSetting(auth()->user(), 'payments_enabled', (bool) $data['enabled']))
                ->successNotificationTitle('Saved'),
            Action::make('export')
                ->label('Export report (CSV)')
                ->icon(Heroicon::OutlinedArrowDownTray)
                ->schema([
                    DatePicker::make('from')->required()->default(now()->startOfMonth()),
                    DatePicker::make('to')->required()->default(now()),
                ])
                ->action(fn (array $data): StreamedResponse => $this->csv(Carbon::parse($data['from'])->startOfDay(), Carbon::parse($data['to'])->endOfDay())),
            Action::make('reconcile')
                ->label('Reconcile now')
                ->icon(Heroicon::OutlinedCheckBadge)
                ->action(fn () => app(ReconciliationService::class)->run())
                ->successNotificationTitle('Reconciliation finished'),
        ];
    }

    private function csv(Carbon $from, Carbon $to): StreamedResponse
    {
        $summary = app(FinancialReport::class)->summary($from, $to);
        $name = sprintf('fitwear-report-%s-%s.csv', $from->toDateString(), $to->toDateString());

        return response()->streamDownload(function () use ($summary, $from, $to): void {
            $out = fopen('php://output', 'w');
            fputcsv($out, ['metric', 'value', 'from', 'to']);
            foreach ($summary as $metric => $value) {
                fputcsv($out, [$metric, $value, $from->toDateString(), $to->toDateString()]);
            }
            fclose($out);
        }, $name, ['Content-Type' => 'text/csv']);
    }
}
