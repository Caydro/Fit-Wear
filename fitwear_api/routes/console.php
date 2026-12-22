<?php

use App\Models\OtpChallenge;
use App\Models\RefreshToken;
use Illuminate\Support\Facades\Schedule;

Schedule::command('sanctum:prune-expired --hours=24')->daily();

Schedule::call(function (): void {
    OtpChallenge::query()->where('created_at', '<', now()->subDay())->delete();
    RefreshToken::query()->where('expires_at', '<', now()->subDays(7))->delete();
})->daily()->name('prune-auth-records')->withoutOverlapping();

Schedule::command('saved-searches:alert')->hourly()->withoutOverlapping();
Schedule::command('deals:process')->everyFifteenMinutes()->withoutOverlapping();
Schedule::command('ledger:reconcile')->dailyAt('03:00')->withoutOverlapping();
