<?php

namespace App\Console\Commands;

use App\Services\Admin\ReconciliationService;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Log;

/**
 * Checks that the books balance and match the payments. Run daily by the scheduler.
 */
#[Signature('ledger:reconcile')]
#[Description('Check the ledger against payments and payouts and record any difference')]
class ReconcileLedger extends Command
{
    /**
     * Prints the result and fails when something doesn't add up, so monitoring notices.
     */
    public function handle(ReconciliationService $reconciliation): int
    {
        $run = $reconciliation->run();
        if ($run->status !== 'ok') {
            Log::error('Ledger reconciliation found differences', ['run' => $run->id, 'issues' => count($run->issues)]);
            $this->error('Differences found: '.count($run->issues));

            return self::FAILURE;
        }

        $this->info('Ledger reconciled.');

        return self::SUCCESS;
    }
}
