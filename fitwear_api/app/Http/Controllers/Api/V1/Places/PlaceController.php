<?php

namespace App\Http\Controllers\Api\V1\Places;

use App\Http\Controllers\Controller;
use App\Support\Http\ApiResponse;
use App\Support\Places\PlacesService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Searching places and naming points on the map, through Google.
 */
class PlaceController extends Controller
{
    public function __construct(private PlacesService $places) {}

    /**
     * Places that match what is being typed.
     */
    public function autocomplete(Request $request): JsonResponse
    {
        $data = $request->validate([
            'q' => ['required', 'string', 'min:2', 'max:100'],
            'lat' => ['nullable', 'numeric', 'between:-90,90', 'required_with:lng'],
            'lng' => ['nullable', 'numeric', 'between:-180,180', 'required_with:lat'],
        ]);

        return ApiResponse::success($this->places->autocomplete(
            $data['q'],
            isset($data['lat']) ? (float) $data['lat'] : null,
            isset($data['lng']) ? (float) $data['lng'] : null,
        ));
    }

    /**
     * The position of a chosen place.
     */
    public function show(string $placeId): JsonResponse
    {
        abort_if(strlen($placeId) > 300, 404);
        $place = $this->places->details($placeId);
        abort_if($place === null, 404);

        return ApiResponse::success($place);
    }

    /**
     * The area and city at a point on the map.
     */
    public function reverseGeocode(Request $request): JsonResponse
    {
        $data = $request->validate([
            'lat' => ['required', 'numeric', 'between:-90,90'],
            'lng' => ['required', 'numeric', 'between:-180,180'],
        ]);

        return ApiResponse::success($this->places->reverseGeocode((float) $data['lat'], (float) $data['lng']));
    }
}
