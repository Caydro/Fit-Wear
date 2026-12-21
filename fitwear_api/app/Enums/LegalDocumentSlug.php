<?php

namespace App\Enums;

enum LegalDocumentSlug: string
{
    case Terms = 'terms';
    case Privacy = 'privacy';
    case ProhibitedItems = 'prohibited-items';

    /**
     * Documents a member must accept to use the app.
     *
     * @return list<self>
     */
    public static function required(): array
    {
        return [self::Terms, self::Privacy];
    }
}
