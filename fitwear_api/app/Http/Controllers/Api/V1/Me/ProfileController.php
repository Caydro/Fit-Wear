<?php

namespace App\Http\Controllers\Api\V1\Me;

use App\Http\Controllers\Controller;
use App\Http\Requests\Me\UpdateProfileRequest;
use App\Http\Resources\MeResource;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;

/**
 * A member's own profile.
 */
class ProfileController extends Controller
{
    /**
     * Saves name, language, city and bio. Anything else that is sent is ignored.
     */
    public function update(UpdateProfileRequest $request): JsonResponse
    {
        $user = $request->user();
        $data = $request->validated();

        DB::transaction(function () use ($user, $data): void {
            $user->fill(Arr::only($data, ['name', 'locale']))->save();

            $profileData = Arr::only($data, ['bio', 'city_id']);
            if ($profileData !== []) {
                $user->ensureProfile()->fill($profileData)->save();
            }
        });

        return ApiResponse::success(MeResource::make($user->refresh())->resolve($request), __('messages.profile.updated'));
    }
}
