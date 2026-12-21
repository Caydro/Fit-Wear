<?php

namespace App\Http\Requests\Auth;

use App\Enums\OtpPurpose;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class SendOtpRequest extends FormRequest
{
    public const PHONE_REGEX = '/^\+[1-9]\d{7,14}$/';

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
            'phone' => ['required', 'string', 'regex:'.self::PHONE_REGEX],
            'purpose' => ['sometimes', Rule::in([OtpPurpose::Login->value])],
        ];
    }

    public function purpose(): OtpPurpose
    {
        return OtpPurpose::from($this->validated('purpose', OtpPurpose::Login->value));
    }
}
