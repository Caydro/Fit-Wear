<?php

namespace App\Services\Settings;

use App\Enums\FeeKey;
use App\Models\FeeSetting;

/**
 * Reads the fee values in force at a given moment. Values are versioned, so a deal can
 * always be re-checked against the fees that applied when it was accepted.
 */
class FeeSettings
{
    /**
     * @return array<string, int>
     */
    public function current(): array
    {
        $now = now();
        $values = [];

        foreach (FeeKey::cases() as $key) {
            $values[$key->value] = (int) (FeeSetting::query()
                ->where('key', $key->value)
                ->where('effective_from', '<=', $now)
                ->orderByDesc('effective_from')
                ->orderByDesc('id')
                ->value('value') ?? 0);
        }

        return $values;
    }
}
