<?php

namespace App\Http\Requests\Me;

use App\Enums\Audience;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * The full set of sizes a member wears.
 */
class UpdateSizesRequest extends FormRequest
{
    public const MAX_SIZES = 30;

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
            'sizes' => ['present', 'array', 'max:'.self::MAX_SIZES],
            'sizes.*.size_value_id' => ['required', 'integer', 'distinct', Rule::exists('size_values', 'id')],
            'sizes.*.audience' => ['required', Rule::in(Audience::values())],
        ];
    }
}
