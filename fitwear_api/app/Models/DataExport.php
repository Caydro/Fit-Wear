<?php

namespace App\Models;

use App\Enums\DataExportStatus;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * A copy of a member's data. The file expires.
 */
#[Fillable(['user_id', 'status', 'path', 'expires_at'])]
#[Hidden(['path'])]
class DataExport extends Model
{
    /**
     * @return BelongsTo<User, $this>
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'status' => DataExportStatus::class,
            'expires_at' => 'datetime',
        ];
    }
}
