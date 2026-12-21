<?php

namespace Tests\Fakes;

use App\Support\Sms\SmsProvider;

class FakeSmsProvider implements SmsProvider
{
    /** @var list<array{to: string, message: string}> */
    public array $sent = [];

    public function send(string $phoneE164, string $message): void
    {
        $this->sent[] = ['to' => $phoneE164, 'message' => $message];
    }

    public function lastCodeFor(string $phoneE164): ?string
    {
        foreach (array_reverse($this->sent) as $sms) {
            if ($sms['to'] === $phoneE164 && preg_match('/\b(\d{6})\b/', $sms['message'], $matches) === 1) {
                return $matches[1];
            }
        }

        return null;
    }
}
