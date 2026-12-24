<?php

namespace App\Http\Requests\Auth;

use Illuminate\Foundation\Http\FormRequest;

/**
 * The code from the SMS.
 */
class VerifyOtpRequest extends FormRequest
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
            'phone' => ['required', 'string', 'regex:'.SendOtpRequest::PHONE_REGEX],
            'code' => ['required', 'string', 'digits:'.config('fitwear.otp.length')],
            'device_name' => ['nullable', 'string', 'max:100'],
        ];
    }
}
