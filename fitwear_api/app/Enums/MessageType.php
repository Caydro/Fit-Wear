<?php

namespace App\Enums;

/**
 * What kind of entry a chat message is.
 */
enum MessageType: string
{
    case Text = 'text';
    case Photo = 'photo';
    /** A deal card: offer, counter, acceptance and so on. */
    case Deal = 'deal';
    /** A meeting-place card: suggested, agreed, declined and so on. */
    case Meeting = 'meeting';
    case System = 'system';
}
