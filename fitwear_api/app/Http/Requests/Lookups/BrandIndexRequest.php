<?php

namespace App\Http\Requests\Lookups;

use Illuminate\Foundation\Http\FormRequest;

/**
 * Searching brands.
 */
class BrandIndexRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'search' => ['nullable', 'string', 'max:60'],
            'local_only' => ['nullable', 'boolean'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:'.config('fitwear.pagination.max_per_page')],
            'cursor' => ['nullable', 'string', 'max:512'],
        ];
    }

    /**
     * The page size, within the allowed limit.
     */
    public function perPage(): int
    {
        return (int) $this->validated('per_page', config('fitwear.pagination.default_per_page'));
    }
}
