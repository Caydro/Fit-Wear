<?php

namespace App\Support\Payments;

/**
 * A verified, final payment result from a provider.
 */
final readonly class GatewayEvent
{
    /**
     * @param  array<string, mixed>  $payload
     */
    public function __construct(
        public string $transactionId,
        public string $paymentReference,
        public bool $success,
        public int $amountMinor,
        public string $currency,
        public bool $isRefund,
        public array $payload,
    ) {}

    /**
     * The same event always gives the same key, so a repeat is ignored.
     */
    public function eventKey(string $gateway): string
    {
        return $gateway.':'.$this->transactionId.':'.($this->isRefund ? 'refund' : ($this->success ? 'paid' : 'failed'));
    }
}
