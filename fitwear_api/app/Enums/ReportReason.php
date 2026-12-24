<?php

namespace App\Enums;

/**
 * Why something was reported.
 */
enum ReportReason: string
{
    case FakeItem = 'fake_item';
    case WrongDetails = 'wrong_details';
    case Scam = 'scam';
    case Offensive = 'offensive';
    case Prohibited = 'prohibited';
    case Spam = 'spam';
    case Other = 'other';
}
