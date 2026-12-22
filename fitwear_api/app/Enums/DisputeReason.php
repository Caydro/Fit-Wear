<?php

namespace App\Enums;

/**
 * Why a member opened a dispute.
 */
enum DisputeReason: string
{
    case NotReceived = 'not_received';
    case NotAsDescribed = 'not_as_described';
    case WrongSize = 'wrong_size';
    case Counterfeit = 'counterfeit';
    case Other = 'other';
}
