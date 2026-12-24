<?php

namespace App\Http\Requests\Me;

use App\Http\Requests\Auth\SendOtpRequest;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * A new phone number, and its code in the second step.
 */
class PhoneRequest extends FormRequest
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
            'phone' => [
                'required',
                'string',
                'regex:'.SendOtpRequest::PHONE_REGEX,
                Rule::unique('users', 'phone_e164')->ignore($this->user()->id),
            ],
            'code' => [$this->routeIs('*.verify') ? 'required' : 'prohibited', 'string', 'digits:'.config('fitwear.otp.length')],
        ];
    }
}
