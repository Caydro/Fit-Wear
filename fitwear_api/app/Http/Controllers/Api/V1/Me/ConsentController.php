<?php

namespace App\Http\Controllers\Api\V1\Me;

use App\Http\Controllers\Controller;
use App\Http\Requests\Me\AcceptConsentsRequest;
use App\Http\Resources\MeResource;
use App\Services\Legal\ConsentService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;

class ConsentController extends Controller
{
    public function store(AcceptConsentsRequest $request, ConsentService $consents): JsonResponse
    {
        $consents->accept($request->user(), $request->validated('documents'), $request->ip());

        return ApiResponse::success(MeResource::make($request->user()->refresh())->resolve($request), __('messages.legal.accepted'));
    }
}
