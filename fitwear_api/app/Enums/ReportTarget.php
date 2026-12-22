<?php

namespace App\Enums;

enum ReportTarget: string
{
    case Item = 'item';
    case User = 'user';
    case Message = 'message';
}
