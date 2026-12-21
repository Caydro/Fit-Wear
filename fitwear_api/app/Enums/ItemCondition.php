<?php

namespace App\Enums;

enum ItemCondition: string
{
    case NewWithTags = 'new_with_tags';
    case NewWithoutTags = 'new_without_tags';
    case LikeNew = 'like_new';
    case Good = 'good';
    case Fair = 'fair';
}
