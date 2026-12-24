<?php

namespace App\Enums;

/**
 * Where a suggested meeting place stands.
 */
enum MeetingPlaceStatus: string
{
    /** Suggested by one member, waiting for the other. */
    case Proposed = 'proposed';
    /** Agreed by both: pinned at the top of the chat. */
    case Accepted = 'accepted';
    /** Declined, withdrawn, removed, replaced, or the deal is done. */
    case Closed = 'closed';
}
