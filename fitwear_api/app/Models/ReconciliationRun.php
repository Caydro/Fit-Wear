<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['status', 'issues', 'totals'])]
class ReconciliationRun extends Model
{
    public const UPDATED_AT = null;

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return ['issues' => 'array', 'totals' => 'array', 'created_at' => 'datetime'];
    }
}
