<?php

namespace App\Console\Commands;

use App\Models\SavedSearch;
use App\Notifications\SavedSearchMatches;
use App\Services\Discovery\ItemSearch;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;

/**
 * Tells members about new items matching their saved searches. Safe to run often: each
 * search remembers when it was last checked.
 */
#[Signature('saved-searches:alert')]
#[Description('Notify members about new items that match their saved searches')]
class SendSavedSearchAlerts extends Command
{
    private const MAX_PER_RUN = 500;

    /**
     * Tells members about new items that match a search they saved.
     */
    public function handle(ItemSearch $search): int
    {
        $sent = 0;

        SavedSearch::query()
            ->where('alert_enabled', true)
            ->with('user')
            ->orderBy('last_checked_at')
            ->limit(self::MAX_PER_RUN)
            ->get()
            ->each(function (SavedSearch $saved) use ($search, &$sent): void {
                $checkedUntil = now();
                $user = $saved->user;

                if ($user === null || $user->trashed() || ! $user->status->canAuthenticate()) {
                    $saved->forceFill(['last_checked_at' => $checkedUntil])->save();

                    return;
                }

                $matches = $search->query($saved->filters ?? [], $user)
                    ->where('items.published_at', '>', $saved->last_checked_at ?? $saved->created_at)
                    ->where('items.published_at', '<=', $checkedUntil)
                    ->orderByDesc('items.published_at')
                    ->limit(50)
                    ->get();

                if ($matches->isNotEmpty()) {
                    $user->notify(new SavedSearchMatches($saved, $matches->count(), $matches->first()));
                    $sent++;
                }

                $saved->forceFill(['last_checked_at' => $checkedUntil])->save();
            });

        $this->info("Alerts sent: {$sent}");

        return self::SUCCESS;
    }
}
