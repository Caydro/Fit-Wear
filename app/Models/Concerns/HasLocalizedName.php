<?php

namespace App\Models\Concerns;

/**
 * For lookup models that store `name_en` and `name_ar` columns.
 */
trait HasLocalizedName
{
    /**
     * The name in the current request locale, falling back to English.
     */
    public function localizedName(?string $locale = null): string
    {
        $locale ??= app()->getLocale();
        $value = $locale === 'ar' ? $this->name_ar : $this->name_en;

        return (string) ($value ?: $this->name_en);
    }
}
