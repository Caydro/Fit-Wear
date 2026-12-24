<?php

namespace App\Http\Requests\Auth;

use Illuminate\Validation\Rules\Password;

/**
 * Setting a new password with the emailed code.
 */
class ResetPasswordRequest extends ForgotPasswordRequest
{
    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            ...parent::rules(),
            'code' => ['required', 'string', 'digits:6'],
            'password' => ['required', 'string', 'confirmed', Password::min(8)->letters()->numbers()],
            'device_name' => ['nullable', 'string', 'max:100'],
        ];
    }
}
