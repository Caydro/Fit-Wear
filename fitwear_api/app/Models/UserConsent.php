<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

/**
 * A legal text a member accepted, with version and time.
 */
#[Fillable(['user_id', 'document_slug', 'version', 'accepted_at', 'ip'])]
class UserConsent extends Model
{
    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'version' => 'integer',
            'accepted_at' => 'datetime',
        ];
    }
}
