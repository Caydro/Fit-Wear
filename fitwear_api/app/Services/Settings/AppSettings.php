<?php

namespace App\Services\Settings;

use App\Models\AppSetting;

class AppSettings
{
    public function get(string $key, mixed $default = null): mixed
    {
        return AppSetting::query()->find($key)?->value ?? $default;
    }

    public function set(string $key, mixed $value): void
    {
        AppSetting::query()->updateOrCreate(['key' => $key], ['value' => $value]);
    }
}
