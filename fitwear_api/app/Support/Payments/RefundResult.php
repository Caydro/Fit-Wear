<?php

namespace App\Support\Payments;

/**
 * Whether the provider accepted a refund.
 */
final readonly class RefundResult
{
    public function __construct(public bool $success, public ?string $reference = null, public ?string $error = null) {}
}
