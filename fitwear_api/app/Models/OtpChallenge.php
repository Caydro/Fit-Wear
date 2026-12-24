<?php

namespace App\Models;

use App\Enums\OtpPurpose;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Model;

/**
 * A code that was sent. Only its hash is stored.
 */
#[Fillable(['phone_e164', 'purpose', 'code_hash', 'expires_at', 'ip'])]
#[Hidden(['code_hash'])]
class OtpChallenge extends Model
{
    /**
     * Not used, not expired.
     */
    public function isOpen(): bool
    {
        return $this->consumed_at === null && $this->expires_at->isFuture();
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'purpose' => OtpPurpose::class,
            'attempts' => 'integer',
            'expires_at' => 'datetime',
            'consumed_at' => 'datetime',
        ];
    }
}
