<?php

namespace App\Support\Realtime;

use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Throwable;

/**
 * Broadcasts without letting a stopped Reverb server break the request: the app falls back
 * to refreshing, so a missed realtime event only delays an update.
 */
final class Realtime
{
    /**
     * Sends the event live. A failure is recorded, never shown to the member.
     */
    public static function send(ShouldBroadcast $event): void
    {
        try {
            broadcast($event);
        } catch (Throwable $e) {
            report($e);
        }
    }
}
