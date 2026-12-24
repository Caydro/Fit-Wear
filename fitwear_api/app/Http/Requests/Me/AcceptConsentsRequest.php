<?php

namespace App\Http\Requests\Me;

use App\Enums\LegalDocumentSlug;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * The documents and versions a member agrees to.
 */
class AcceptConsentsRequest extends FormRequest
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
            'documents' => ['required', 'array', 'min:1', 'max:5'],
            'documents.*.slug' => ['required', 'distinct', Rule::enum(LegalDocumentSlug::class)],
            'documents.*.version' => ['required', 'integer', 'min:1'],
        ];
    }
}
