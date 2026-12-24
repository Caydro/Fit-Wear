<?php

namespace App\Support\Payments;

use Carbon\CarbonInterface;

/**
 * The payment page for one payment, and until when it works.
 */
final readonly class CheckoutSession
{
    public function __construct(
        public string $reference,
        public string $url,
        public CarbonInterface $expiresAt,
    ) {}
}
