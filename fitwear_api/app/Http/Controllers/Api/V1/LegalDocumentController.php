<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\LegalDocumentSlug;
use App\Http\Controllers\Controller;
use App\Http\Resources\LegalDocumentResource;
use App\Models\LegalDocument;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Terms, privacy policy and prohibited items.
 */
class LegalDocumentController extends Controller
{
    /**
     * Latest published version in the request language, falling back to English.
     */
    public function show(Request $request, LegalDocumentSlug $slug): JsonResponse
    {
        $document = LegalDocument::latestPublished($slug->value, app()->getLocale())
            ?? LegalDocument::latestPublished($slug->value, 'en');

        abort_if($document === null, 404);

        return ApiResponse::success(LegalDocumentResource::make($document)->resolve($request));
    }
}
