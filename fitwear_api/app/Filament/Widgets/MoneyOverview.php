<?php

namespace App\Filament\Widgets;

use App\Filament\Support\Money;
use App\Models\User;
use App\Services\Admin\FinancialReport;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;

/**
 * The last 30 days at a glance, for admins.
 */
class MoneyOverview extends StatsOverviewWidget
{
    /**
     * Money is for admins only.
     */
    public static function canView(): bool
    {
        $user = auth()->user();

        return $user instanceof User && $user->isAdmin();
    }

    /**
     * The main numbers on the dashboard.
     */
    protected function getStats(): array
    {
        $summary = app(FinancialReport::class)->summary(now()->subDays(30), now());
        $revenue = $summary['revenue_commission_minor'] + $summary['revenue_protection_minor'] + $summary['revenue_payout_fees_minor'];

        return [
            Stat::make('GMV (30 days)', Money::format($summary['gmv_minor']))->description($summary['payments_count'].' payments'),
            Stat::make('Revenue (30 days)', Money::format($revenue))->description('VAT collected '.Money::format($summary['vat_collected_minor'])),
            Stat::make('Held in escrow', Money::format($summary['held_now_minor'])),
            Stat::make('Payouts waiting', Money::format($summary['payouts_pending_minor'])),
            Stat::make('Open disputes', (string) $summary['disputes_open']),
            Stat::make('Refunds (30 days)', Money::format($summary['refunds_minor'])),
        ];
    }
}
