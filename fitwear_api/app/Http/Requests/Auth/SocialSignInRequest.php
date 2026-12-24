<?php

namespace App\Http\Requests\Auth;

use App\Enums\SocialProvider;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * The token from Google or Apple.
 */
class SocialSignInRequest extends FormRequest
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
            'provider' => ['required', Rule::enum(SocialProvider::class)],
            'id_token' => ['required', 'string', 'max:4096'],
            // Apple only: the raw nonce whose SHA-256 the app put in the sign-in request.
            'nonce' => ['nullable', 'string', 'max:128'],
            // Apple sends the name only on the very first sign-in, outside the token.
            'name' => ['nullable', 'string', 'max:80'],
            'device_name' => ['nullable', 'string', 'max:100'],
        ];
    }
}
