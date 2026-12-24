<?php

namespace App\Services\Settings;

use App\Models\AppSetting;

/**
 * Values staff can change while the app runs, kept in the database.
 */
class AppSettings
{
    /**
     * A value, or the default when it was never set.
     */
    public function get(string $key, mixed $default = null): mixed
    {
        return AppSetting::query()->find($key)?->value ?? $default;
    }

    /**
     * Saves a value.
     */
    public function set(string $key, mixed $value): void
    {
        AppSetting::query()->updateOrCreate(['key' => $key], ['value' => $value]);
    }
}
