<?php

namespace App\Console\Commands;

use App\Services\Deals\DealService;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;

/**
 * Expires unanswered offers and completes exchanges past the auto-confirm period.
 */
#[Signature('deals:process')]
#[Description('Expire stale offers and auto-confirm finished exchanges')]
class ProcessDeals extends Command
{
    /**
     * Expires unanswered offers and completes deals nobody objected to.
     */
    public function handle(DealService $deals): int
    {
        $expired = $deals->expireStale();
        $confirmed = $deals->autoConfirm();
        $this->info("Expired: {$expired}, auto-confirmed: {$confirmed}");

        return self::SUCCESS;
    }
}
