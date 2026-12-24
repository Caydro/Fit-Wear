<?php

namespace App\Enums;

/**
 * What a sign-in code is for, so a code for one thing can't be used for another.
 */
enum OtpPurpose: string
{
    case Login = 'login';
    case VerifyPhone = 'verify_phone';
}
