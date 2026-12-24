<?php

namespace App\Enums;

/**
 * Services a member can sign in with.
 */
enum SocialProvider: string
{
    case Google = 'google';
    case Apple = 'apple';
}
