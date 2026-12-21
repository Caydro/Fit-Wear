<?php

namespace App\Support\Sms;

/**
 * Sends text messages. Swap the implementation in AppServiceProvider to change provider.
 */
interface SmsProvider
{
    /**
     * @param  string  $phoneE164  Recipient in E.164 format, e.g. +201001234567.
     */
    public function send(string $phoneE164, string $message): void;
}
