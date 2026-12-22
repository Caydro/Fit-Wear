<?php

namespace App\Support\Payments;

final readonly class RefundResult
{
    public function __construct(public bool $success, public ?string $reference = null, public ?string $error = null) {}
}
