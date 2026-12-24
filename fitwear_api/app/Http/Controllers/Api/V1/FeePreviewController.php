<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\Money\FeeCalculator;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * "You will receive X": calculated on the server so the app never does money maths.
 */
class FeePreviewController extends Controller
{
    /**
     * What the seller would get at this price.
     */
    public function __invoke(Request $request, FeeCalculator $fees): JsonResponse
    {
        $data = $request->validate(['price_minor' => ['required', 'integer', 'min:100', 'max:10000000']]);

        return ApiResponse::success([
            ...$fees->sellerPreview((int) $data['price_minor']),
            'currency' => config('fitwear.currency.code'),
        ]);
    }
}
