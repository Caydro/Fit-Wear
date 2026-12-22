<?php

namespace App\Support\Payments;

use Carbon\CarbonInterface;

final readonly class CheckoutSession
{
    public function __construct(
        public string $reference,
        public string $url,
        public CarbonInterface $expiresAt,
    ) {}
}
