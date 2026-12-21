<?php

namespace App\Enums;

enum MessageType: string
{
    case Text = 'text';
    case Photo = 'photo';
    /** A deal card: offer, counter, acceptance and so on. */
    case Deal = 'deal';
    case System = 'system';
}
