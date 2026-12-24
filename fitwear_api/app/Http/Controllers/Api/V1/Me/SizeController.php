<?php

namespace App\Http\Controllers\Api\V1\Me;

use App\Http\Controllers\Controller;
use App\Http\Requests\Me\UpdateSizesRequest;
use App\Http\Resources\UserSizeResource;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * The sizes a member wears, used to filter items.
 */
class SizeController extends Controller
{
    /**
     * This member's sizes.
     */
    public function index(Request $request): JsonResponse
    {
        return ApiResponse::success($this->sizes($request));
    }

    /**
     * Replaces the whole "My sizes" list in one go.
     */
    public function update(UpdateSizesRequest $request): JsonResponse
    {
        $user = $request->user();

        DB::transaction(function () use ($user, $request): void {
            $user->sizes()->delete();
            $user->sizes()->createMany(collect($request->validated('sizes'))->map(fn (array $size): array => [
                'size_value_id' => $size['size_value_id'],
                'audience' => $size['audience'],
            ])->all());
        });

        return ApiResponse::success($this->sizes($request), __('messages.profile.sizes_updated'));
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    private function sizes(Request $request): array
    {
        return UserSizeResource::collection(
            $request->user()->sizes()->with('sizeValue.sizeSystem')->orderBy('id')->get()
        )->resolve($request);
    }
}
