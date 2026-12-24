<?php

namespace App\Http\Requests\Me;

use Illuminate\Foundation\Http\FormRequest;

/**
 * A saved place. Changes may send only some fields.
 */
class AddressRequest extends FormRequest
{
    public const MAX_ADDRESSES = 10;

    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        $required = $this->isMethod('post') ? 'required' : 'sometimes';

        return [
            'label' => [$required, 'string', 'min:1', 'max:40'],
            'latitude' => [$required, 'numeric', 'between:-90,90'],
            'longitude' => [$required, 'numeric', 'between:-180,180'],
            'area' => ['sometimes', 'nullable', 'string', 'max:120'],
            'address_line' => ['sometimes', 'nullable', 'string', 'max:200'],
            'is_default' => ['sometimes', 'boolean'],
        ];
    }
}
