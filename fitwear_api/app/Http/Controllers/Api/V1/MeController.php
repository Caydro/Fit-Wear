<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\MeResource;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * The signed-in member.
 */
class MeController extends Controller
{
    /**
     * This member's own account, with private details.
     */
    public function show(Request $request): JsonResponse
    {
        return ApiResponse::success(MeResource::make($request->user())->resolve($request));
    }
}
