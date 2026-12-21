<?php

namespace App\Exceptions;

use RuntimeException;

/**
 * A business-rule refusal with a machine-readable code the app can act on
 * (for example "phone_unverified" opens the verify-phone screen).
 */
class ApiException extends RuntimeException
{
    public function __construct(public readonly int $status, string $message, public readonly string $errorCode)
    {
        parent::__construct($message);
    }
}
