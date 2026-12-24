<?php

namespace App\Http\Requests\Me;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * The profile fields a member may change.
 */
class UpdateProfileRequest extends FormRequest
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
            'name' => ['sometimes', 'required', 'string', 'min:2', 'max:80'],
            'bio' => ['sometimes', 'nullable', 'string', 'max:300'],
            'city_id' => ['sometimes', 'nullable', 'integer', Rule::exists('cities', 'id')->where('is_active', true)],
            'locale' => ['sometimes', 'required', Rule::in(config('fitwear.supported_locales'))],
        ];
    }
}
